#define TRADEAI_EXPERT
#property version "2.10"
#include "XAUUSD_SwingDetector.mq5"
#include <Trade/Trade.mqh>

input bool InpEnableOrders = true; // Tester and demo; live accounts stay blocked
input double InpFixedLot = 0.01;
input double InpMaxLossUSD = 10.0; // Initial approximate dollar stop loss
input double InpTakeProfitUSD = 20.0; // Initial approximate fixed dollar target
input double InpProtectAtProfitUSD = 5.0; // Set SL after floating profit reaches this amount
input double InpLockedProfitUSD = 1.0; // Approximate profit retained by the protective SL
input int InpBOSATRPeriod = 14;
input double InpBOSBreakBufferATR = 0.10;
input double InpBOSMinBodyATR = 0.60;
input double InpBOSMinBodyRatio = 0.60;
input double InpBOSRetestATR = 0.20;
input int InpBOSRetestBars = 6;
input ulong InpMagic = 123456;
CTrade trade;
int bosATRHandle = INVALID_HANDLE;
bool pendingBOS = false, pendingBullish = false;
double pendingBOSLevel = 0;
datetime pendingBOSTime = 0;
int closedCount, wins, losses, lossStreak, maxLossStreak;
double grossWin, grossLoss, maxDrawdown, peakEquity, largestWin, largestLoss;
datetime pauseUntil, started, previousReview;
int barsAnalyzed;
int entrySignals, orderAttempts, filledEntries;

double RoundVolume(const double volume)
{
   const double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   const double minimum = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   const double maximum = MathMin(10.0, SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX));
   if(step <= 0 || volume < minimum) return 0;
   const double rounded = NormalizeDouble(MathFloor(MathMin(volume, maximum) / step + 1e-9) * step, 8);
   return rounded >= minimum ? rounded : 0;
}

bool OrdersEnabled()
{
   if(!InpEnableOrders) return false;
   if(MQLInfoInteger(MQL_TESTER)) return true;
   return AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_DEMO;
}

bool OwnPosition()
{
   return PositionSelect(_Symbol) && (ulong)PositionGetInteger(POSITION_MAGIC) == InpMagic;
}

void LogEntryBlock(const string reason)
{
   Print("TradeAi BLOCKED | ", reason);
}

double EntryATR()
{
   double value[1];
   if(bosATRHandle == INVALID_HANDLE || CopyBuffer(bosATRHandle, 0, 1, 1, value) != 1)
      return 0;
   return value[0];
}

void ExecuteBOSPosition(const MqlRates &bar, const bool bullish)
{
   ++entrySignals;
   const string side = bullish ? "LONG" : "SHORT";
   const string label = side + " BOS RETEST";
   PrintFormat("TradeAi SIGNAL | %s | %s | close=%.*f",
               label, TimeToString(bar.time), _Digits, bar.close);
   DrawStructureEvent(label, bar.time - PeriodSeconds(_Period), bar.close,
                      bar, bar.close, bullish ? clrBlue : clrRed, STYLE_SOLID);
   if(!MQLInfoInteger(MQL_TESTER)) { Alert(label); PlaySound(InpBOSSound); }
   if(!OrdersEnabled()) { LogEntryBlock("orders disabled or account is not tester/demo"); return; }
   if(OwnPosition())
   {
      const bool currentBullish = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY;
      if(currentBullish == bullish)
      {
         Print("TradeAi HOLD | existing position already follows ", side, " BOS");
         return;
      }
      const ulong ticket = (ulong)PositionGetInteger(POSITION_TICKET);
      Print("TradeAi REVERSE | closing opposite ticket=", ticket);
      if(!trade.PositionClose(ticket) || trade.ResultRetcode() != TRADE_RETCODE_DONE)
      {
         Print("TradeAi REVERSE_FAILED | retcode=", trade.ResultRetcode(), " | ",
               trade.ResultRetcodeDescription());
         return;
      }
   }
   else if(PositionSelect(_Symbol))
   { LogEntryBlock("another position on symbol is not owned by this EA"); return; }
   const double volume = RoundVolume(InpFixedLot);
   if(volume <= 0) { LogEntryBlock("fixed lot is below broker minimum or invalid"); return; }
   ++orderAttempts;
   PrintFormat("TradeAi ORDER_ATTEMPT | %s BOS | lots=%.4f | no SL | no TP", side, volume);
   const bool sent = bullish ? trade.Buy(volume, _Symbol, 0, 0, 0, "TradeAi LONG BOS") :
                               trade.Sell(volume, _Symbol, 0, 0, 0, "TradeAi SHORT BOS");
   const uint code = trade.ResultRetcode();
   if(!sent || (code != TRADE_RETCODE_DONE && code != TRADE_RETCODE_DONE_PARTIAL))
      Print("TradeAi ORDER_RESULT | retcode=", code, " | ", trade.ResultRetcodeDescription());
   else
   {
      ++filledEntries;
      Print("TradeAi FILLED | deal=", trade.ResultDeal(), " | price=", trade.ResultPrice(),
            " | volume=", trade.ResultVolume());
   }
}

void HandleSignal(const MqlRates &bar, const bool bullish,
                  const double previousHigh, const double previousLow)
{
   const double atr = EntryATR();
   const double level = bullish ? previousHigh : previousLow;
   const double body = MathAbs(bar.close - bar.open);
   const double range = bar.high - bar.low;
   const double breakDistance = bullish ? bar.close - level : level - bar.close;
   const string side = bullish ? "LONG" : "SHORT";
   if(atr <= 0 || level <= 0 || range <= 0)
   { Print("TradeAi BOS_FILTERED | ", side, " | ATR/level/range unavailable"); return; }
   if(breakDistance < atr * InpBOSBreakBufferATR ||
      body < atr * InpBOSMinBodyATR || body / range < InpBOSMinBodyRatio)
   {
      PrintFormat("TradeAi BOS_FILTERED | %s | breakATR=%.2f | bodyATR=%.2f | bodyRatio=%.2f",
                  side, breakDistance / atr, body / atr, body / range);
      return;
   }
   pendingBOS = true;
   pendingBullish = bullish;
   pendingBOSLevel = level;
   pendingBOSTime = bar.time;
   PrintFormat("TradeAi BOS_PENDING | %s | level=%.*f | expires after %d bars",
               side, _Digits, level, InpBOSRetestBars);
}

void ProcessBOSRetest()
{
   if(!pendingBOS) return;
   MqlRates bars[1];
   if(CopyRates(_Symbol, _Period, 1, 1, bars) != 1 || bars[0].time <= pendingBOSTime)
      return;
   const int elapsed = iBarShift(_Symbol, _Period, pendingBOSTime, true) - 1;
   if(elapsed > InpBOSRetestBars)
   {
      Print("TradeAi BOS_EXPIRED | no valid retest");
      pendingBOS = false;
      return;
   }
   const double atr = EntryATR();
   if(atr <= 0) return;
   const double tolerance = atr * InpBOSRetestATR;
   const bool touched = pendingBullish ?
      (bars[0].low >= pendingBOSLevel - tolerance && bars[0].low <= pendingBOSLevel + tolerance) :
      (bars[0].high >= pendingBOSLevel - tolerance && bars[0].high <= pendingBOSLevel + tolerance);
   const bool rejected = pendingBullish ?
      (bars[0].close > pendingBOSLevel && bars[0].close > bars[0].open) :
      (bars[0].close < pendingBOSLevel && bars[0].close < bars[0].open);
   if(!touched || !rejected) return;
   const bool bullish = pendingBullish;
   pendingBOS = false;
   PrintFormat("TradeAi BOS_RETEST_CONFIRMED | %s | level=%.*f | close=%.*f",
               bullish ? "LONG" : "SHORT", _Digits, pendingBOSLevel, _Digits, bars[0].close);
   ExecuteBOSPosition(bars[0], bullish);
}

void MonitorLongTrade()
{
   if(!OwnPosition()) return;
   const double entry = PositionGetDouble(POSITION_PRICE_OPEN);
   const double current = PositionGetDouble(POSITION_PRICE_CURRENT);
   const datetime opened = (datetime)PositionGetInteger(POSITION_TIME);
   const double profit = PositionGetDouble(POSITION_PROFIT);
   MqlRates marker;
   marker.time = iTime(_Symbol, _Period, 0) + PeriodSeconds(_Period);
   const string name = "TradeAi_OpenTrade";
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TREND, 0, opened, entry, marker.time, current);
   ObjectMove(0, name, 0, opened, entry);
   ObjectMove(0, name, 1, marker.time, current);
   ObjectSetInteger(0, name, OBJPROP_COLOR, profit >= 0 ? clrGreen : clrRed);
}

void EnsureDollarExits()
{
   if(!OwnPosition())
      return;
   const bool bullish = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY;
   const double entry = PositionGetDouble(POSITION_PRICE_OPEN);
   const double volume = PositionGetDouble(POSITION_VOLUME);
   const double tick = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double profitPerPriceUnit = 0;
   const ENUM_ORDER_TYPE side = bullish ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   const double sampleExit = bullish ? entry + 1.0 : entry - 1.0;
   if(tick <= 0 || volume <= 0 ||
      !OrderCalcProfit(side, _Symbol, volume, entry, sampleExit, profitPerPriceUnit) ||
      profitPerPriceUnit <= 0)
      return;
   const double oldStop = PositionGetDouble(POSITION_SL);
   const double oldTarget = PositionGetDouble(POSITION_TP);
   if(oldStop > 0 && oldTarget > 0) return;
   const double stopDistance = InpMaxLossUSD / profitPerPriceUnit;
   const double targetDistance = InpTakeProfitUSD / profitPerPriceUnit;
   double rawStop = bullish ? entry - stopDistance : entry + stopDistance;
   MqlTick quote;
   if(!SymbolInfoTick(_Symbol, quote)) return;
   const double clearance = MathMax(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL),
                                    SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL)) * _Point + tick;
   rawStop = bullish ? MathMin(rawStop, quote.bid - clearance) :
                       MathMax(rawStop, quote.ask + clearance);
   const double stop = NormalizeDouble((bullish ? MathFloor(rawStop / tick) :
                                                 MathCeil(rawStop / tick)) * tick, _Digits);
   double rawTarget = bullish ? entry + targetDistance : entry - targetDistance;
   rawTarget = bullish ? MathMax(rawTarget, quote.ask + clearance) :
                         MathMin(rawTarget, quote.bid - clearance);
   const double target = NormalizeDouble((bullish ? MathCeil(rawTarget / tick) :
                                                   MathFloor(rawTarget / tick)) * tick, _Digits);
   const double requestedStop = oldStop > 0 ? oldStop : stop;
   const double requestedTarget = oldTarget > 0 ? oldTarget : target;
   const ulong ticket = (ulong)PositionGetInteger(POSITION_TICKET);
   if(requestedStop > 0 && requestedTarget > 0 &&
      trade.PositionModify(ticket, requestedStop, requestedTarget) &&
      trade.ResultRetcode() == TRADE_RETCODE_DONE)
      PrintFormat("TradeAi EXITS_SET | ticket=%I64u | max loss about=$%.2f | target about=$%.2f | SL=%.*f | TP=%.*f",
                  ticket, InpMaxLossUSD, InpTakeProfitUSD, _Digits, requestedStop,
                  _Digits, requestedTarget);
   else
      Print("TradeAi EXITS_REJECTED | ticket=", ticket, " | retcode=", trade.ResultRetcode(),
            " | ", trade.ResultRetcodeDescription());
}

void ProtectDollarProfit()
{
   if(!OwnPosition() || PositionGetDouble(POSITION_PROFIT) < InpProtectAtProfitUSD)
      return;
   const bool bullish = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY;
   const double entry = PositionGetDouble(POSITION_PRICE_OPEN);
   const double volume = PositionGetDouble(POSITION_VOLUME);
   const double oldStop = PositionGetDouble(POSITION_SL);
   const double target = PositionGetDouble(POSITION_TP);
   const double tick = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double profitPerPriceUnit = 0;
   const ENUM_ORDER_TYPE side = bullish ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   const double sampleExit = bullish ? entry + 1.0 : entry - 1.0;
   if(tick <= 0 || volume <= 0 ||
      !OrderCalcProfit(side, _Symbol, volume, entry, sampleExit, profitPerPriceUnit) ||
      profitPerPriceUnit <= 0)
      return;
   const double distance = InpLockedProfitUSD / profitPerPriceUnit;
   const double rawStop = bullish ? entry + distance : entry - distance;
   const double stop = NormalizeDouble((bullish ? MathCeil(rawStop / tick) :
                                                 MathFloor(rawStop / tick)) * tick, _Digits);
   if((oldStop > 0 && (bullish ? oldStop >= stop : oldStop <= stop)))
      return;
   MqlTick quote;
   if(!SymbolInfoTick(_Symbol, quote)) return;
   const double clearance = MathMax(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL),
                                    SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL)) * _Point + tick;
   if(bullish ? stop >= quote.bid - clearance : stop <= quote.ask + clearance)
      return;
   const ulong ticket = (ulong)PositionGetInteger(POSITION_TICKET);
   if(trade.PositionModify(ticket, stop, target) && trade.ResultRetcode() == TRADE_RETCODE_DONE)
      PrintFormat("TradeAi PROFIT_PROTECTED | ticket=%I64u | trigger=$%.2f | locked about=$%.2f | SL=%.*f",
                  ticket, InpProtectAtProfitUSD, InpLockedProfitUSD, _Digits, stop);
   else
      Print("TradeAi PROTECT_REJECTED | ticket=", ticket, " | retcode=", trade.ResultRetcode(),
            " | ", trade.ResultRetcodeDescription());
}

void CloseTrade_AtTP(const double net) { Print("TradeAi take profit. Net deal P&L: ", net); }
void CloseTrade_AtSL(const double net) { Print("TradeAi stop loss. Net deal P&L: ", net); }

#include "StrategyReports.mqh"

int OnInit()
{
   if(RoundVolume(InpFixedLot) <= 0)
   {
      Print("TradeAi INVALID_INPUT | InpFixedLot must match broker minimum/step; received ", InpFixedLot);
      return INIT_PARAMETERS_INCORRECT;
   }
   if(InpMaxLossUSD <= 0)
   {
      Print("TradeAi INVALID_INPUT | InpMaxLossUSD must be greater than zero; received ",
            InpMaxLossUSD);
      return INIT_PARAMETERS_INCORRECT;
   }
   if(InpTakeProfitUSD <= 0)
   {
      Print("TradeAi INVALID_INPUT | InpTakeProfitUSD must be greater than zero; received ",
            InpTakeProfitUSD);
      return INIT_PARAMETERS_INCORRECT;
   }
   if(InpLockedProfitUSD <= 0 || InpProtectAtProfitUSD <= InpLockedProfitUSD)
   {
      Print("TradeAi INVALID_INPUT | require 0 < InpLockedProfitUSD < InpProtectAtProfitUSD; locked=",
            InpLockedProfitUSD, " | trigger=", InpProtectAtProfitUSD);
      return INIT_PARAMETERS_INCORRECT;
   }
   if(InpBOSATRPeriod < 2 || InpBOSBreakBufferATR < 0 || InpBOSMinBodyATR <= 0 ||
      InpBOSMinBodyRatio <= 0 || InpBOSMinBodyRatio > 1 || InpBOSRetestATR <= 0 ||
      InpBOSRetestBars < 1)
   {
      Print("TradeAi INVALID_INPUT | invalid BOS confirmation settings");
      return INIT_PARAMETERS_INCORRECT;
   }
   bosATRHandle = iATR(_Symbol, _Period, InpBOSATRPeriod);
   if(bosATRHandle == INVALID_HANDLE)
   {
      Print("TradeAi INIT_FAILED | unable to create BOS ATR handle");
      return INIT_FAILED;
   }
   trade.SetExpertMagicNumber(InpMagic);
   trade.SetDeviationInPoints(10);
   trade.SetTypeFillingBySymbol(_Symbol);
   ObjectsDeleteAll(0, "TradeAi_");
   if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_VISUAL_MODE))
      ChartSetInteger(0, CHART_SHOW_GRID, false);
   Print("TradeAi START | tester=", MQLInfoInteger(MQL_TESTER), " | orders=", OrdersEnabled(),
         " | mode=BOS reversal | fixed lot=", RoundVolume(InpFixedLot),
         " | max loss about=$", InpMaxLossUSD,
         " | fixed target about=$", InpTakeProfitUSD,
         " | protect trigger=$", InpProtectAtProfitUSD,
         " | locked profit about=$", InpLockedProfitUSD,
         " | BOS=close+displacement+retest");
   started = TimeCurrent();
   peakEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   TrackTradingStats();
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   if(bosATRHandle != INVALID_HANDLE) IndicatorRelease(bosATRHandle);
}

void OnTick()
{
   static datetime lastBar = 0;
   static datetime lastDashboard = 0;
   const datetime now = TimeCurrent();
   const datetime currentBar = iTime(_Symbol, _Period, 0);
   if(currentBar != 0 && currentBar != lastBar)
   {
      lastBar = currentBar;
      ++barsAnalyzed;
   }
   ProcessBOSRetest();
   ProcessStructure(InpSwingLength);
   EnsureDollarExits();
   ProtectDollarProfit();
   const double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   peakEquity = MathMax(peakEquity, equity);
   if(peakEquity > 0) maxDrawdown = MathMax(maxDrawdown, 100 * (peakEquity - equity) / peakEquity);
   if(now != lastDashboard)
   {
      lastDashboard = now;
      MonitorLongTrade();
      DisplayDashboard();
      DailyPerformanceReview();
   }
}

double OnTester()
{
   PrintFormat("TradeAi SUMMARY | signals=%d | order attempts=%d | fills=%d",
               entrySignals, orderAttempts, filledEntries);
   return GenerateBacktestReport();
}

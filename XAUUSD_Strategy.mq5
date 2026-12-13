#define TRADEAI_EXPERT
#property version "1.20"
#include "XAUUSD_SwingDetector.mq5"
#include <Trade/Trade.mqh>

input bool InpEnableOrders = true; // Tester and demo; live accounts stay blocked
input double InpRiskPercent = 0.5;
input int InpATRPeriod = 14;
input double InpStopATRBuffer = 0.35; // Beyond the signal structure
input double InpMinStopATR = 1.50; // Keep SL outside normal M5 noise
input double InpMaxStopATR = 3.00; // Skip setups with excessive structural risk
input double InpRewardRisk = 2.50;
input double InpBreakEvenAtR = 1.50;
input double InpBreakEvenLockR = 0.10;
input double InpTrailStartR = 1.80;
input double InpTrailATR = 1.50;
input ulong InpMagic = 123456;
CTrade trade;
double tradeEntry, tradeStop;
datetime lastManagedBar;
int atrHandle = INVALID_HANDLE;
ENUM_ORDER_TYPE tradeSide;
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

double CalculateLotSize(const double equity, const double risk, const double sl_pips)
{
   double loss;
   if(sl_pips <= 0 || !OrderCalcProfit(tradeSide, _Symbol, 1, tradeEntry, tradeStop, loss) ||
      loss >= 0) return 0;
   return equity * risk / 100 / -loss;
}

double ValidateLotSize(double volume, const double equity, const double maxRisk = 10)
{
   if(volume <= 0) return 0;
   volume = MathMin(volume, CalculateLotSize(equity, maxRisk, MathAbs(tradeEntry - tradeStop) / _Point));
   if(lossStreak >= 2) volume *= 0.5;
   const double rate = closedCount ? 100.0 * wins / closedCount : 0;
   volume = RoundVolume(volume * (closedCount == 0 || rate >= 70 ? 1 : rate >= 50 ? 0.75 : 0.5));
   double margin;
   if(volume <= 0 || !OrderCalcMargin(tradeSide, _Symbol, volume, tradeEntry, margin)) return 0;
   const double budget = AccountInfoDouble(ACCOUNT_MARGIN_FREE) * 0.5;
   return margin > budget ? RoundVolume(volume * budget / margin) : volume;
}

bool PlaceLongEntry(const double volume, const double stop, const double target)
{
   return trade.Buy(volume, _Symbol, tradeEntry, stop, target, "TradeAi LONG");
}

bool PlaceShortEntry(const double volume, const double stop, const double target)
{
   return trade.Sell(volume, _Symbol, tradeEntry, stop, target, "TradeAi SHORT");
}

double CurrentATR()
{
   double value[1];
   if(atrHandle == INVALID_HANDLE || CopyBuffer(atrHandle, 0, 1, 1, value) != 1)
      return 0;
   return value[0];
}

bool OrdersEnabled()
{
   if(!InpEnableOrders) return false;
   if(MQLInfoInteger(MQL_TESTER)) return true;
   return AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_DEMO;
}

void LogEntryBlock(const string reason)
{
   Print("TradeAi BLOCKED | ", reason);
}

void HandleSignal(const MqlRates &bar, const bool bullish,
                  const double previousHigh, const double previousLow)
{
   ++entrySignals;
   const string side = bullish ? "LONG" : "SHORT";
   const string label = side + (signalConfidence > 0 ?
                                " " + DoubleToString(signalConfidence, 1) + "%" : " BOS");
   PrintFormat("TradeAi SIGNAL | %s | %s | close=%.*f",
               label, TimeToString(bar.time), _Digits, bar.close);
   DrawStructureEvent(label, bar.time - PeriodSeconds(_Period), bar.close,
                      bar, bar.close, bullish ? clrBlue : clrRed, STYLE_SOLID);
   if(!MQLInfoInteger(MQL_TESTER)) { Alert(label); PlaySound(InpBOSSound); }
   if(!OrdersEnabled()) { LogEntryBlock("orders disabled or demo checklist incomplete"); return; }
   if(PositionSelect(_Symbol)) { LogEntryBlock("position already open on symbol"); return; }
   if(TimeCurrent() < pauseUntil) { LogEntryBlock("loss streak pause"); return; }
   MqlTick quote;
   if(!SymbolInfoTick(_Symbol, quote) || quote.ask <= 0 || quote.bid <= 0)
   { LogEntryBlock("valid quote unavailable"); return; }
   tradeEntry = bullish ? quote.ask : quote.bid;
   tradeSide = bullish ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   const double tick = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tick <= 0) { LogEntryBlock("invalid symbol tick size"); return; }
   const double atr = CurrentATR();
   if(atr <= 0) { LogEntryBlock("ATR unavailable"); return; }
   const double distantStructure = bullish ? previousLow : previousHigh;
   const bool structureUsable = distantStructure > 0 &&
      (bullish ? tradeEntry - distantStructure : distantStructure - tradeEntry) <= atr * InpMaxStopATR;
   const double anchor = structureUsable ?
                         (bullish ? MathMin(distantStructure, bar.low) : MathMax(distantStructure, bar.high)) :
                         (bullish ? bar.low : bar.high);
   const double structuralStop = bullish ? anchor - atr * InpStopATRBuffer :
                                           anchor + atr * InpStopATRBuffer;
   const double minimumRisk = atr * InpMinStopATR;
   tradeStop = bullish ? MathMin(structuralStop, tradeEntry - minimumRisk) :
                         MathMax(structuralStop, tradeEntry + minimumRisk);
   const double minimum = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   tradeStop = bullish ? MathMin(tradeStop, quote.bid - minimum - tick) :
                         MathMax(tradeStop, quote.ask + minimum + tick);
   tradeStop = NormalizeDouble((bullish ? MathFloor(tradeStop / tick) : MathCeil(tradeStop / tick)) * tick, _Digits);
   const double risk = bullish ? tradeEntry - tradeStop : tradeStop - tradeEntry;
   if(tradeStop <= 0 || risk <= 0) { LogEntryBlock("invalid stop loss"); return; }
   if(risk > atr * InpMaxStopATR)
   {
      PrintFormat("TradeAi BLOCKED | structural stop too wide | risk=%.2f | ATR=%.2f", risk, atr);
      return;
   }
   double target = bullish ? MathMax(tradeEntry + risk * InpRewardRisk, quote.bid + minimum + tick) :
                             MathMin(tradeEntry - risk * InpRewardRisk, quote.ask - minimum - tick);
   target = NormalizeDouble((bullish ? MathCeil(target / tick) : MathFloor(target / tick)) * tick, _Digits);
   if(target <= 0) { LogEntryBlock("invalid take profit"); return; }
   const double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double volume = ValidateLotSize(CalculateLotSize(equity, InpRiskPercent, risk / _Point), equity);
   if(volume <= 0)
   {
      double oneLot = 0;
      const bool estimated = OrderCalcProfit(tradeSide, _Symbol, 1, tradeEntry, tradeStop, oneLot);
      PrintFormat("TradeAi BLOCKED | no eligible volume | equity=%.2f | risk budget=%.2f | minimum lot=%.4f | minimum-lot loss estimate=%.2f | estimate valid=%s | free margin=%.2f",
                  equity, equity * InpRiskPercent / 100, SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN),
                  MathAbs(oneLot) * SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN),
                  estimated ? "yes" : "no", AccountInfoDouble(ACCOUNT_MARGIN_FREE));
      return;
   }
   ++orderAttempts;
   PrintFormat("TradeAi ORDER_ATTEMPT | %s | lots=%.4f | quote=%.*f | SL=%.*f | TP=%.*f",
               side, volume, _Digits, tradeEntry, _Digits, tradeStop, _Digits, target);
   const bool sent = bullish ? PlaceLongEntry(volume, tradeStop, target) : PlaceShortEntry(volume, tradeStop, target);
   const uint code = trade.ResultRetcode();
   if(!sent || (code != TRADE_RETCODE_DONE && code != TRADE_RETCODE_DONE_PARTIAL))
      Print("TradeAi ORDER_RESULT | retcode=", code, " | ", trade.ResultRetcodeDescription());
   else
   {
      ++filledEntries;
      Print("TradeAi FILLED | deal=", trade.ResultDeal(), " | price=", trade.ResultPrice(),
            " | volume=", trade.ResultVolume());
      ObjectCreate(0, "TradeAi_SL", OBJ_HLINE, 0, 0, tradeStop);
      ObjectSetDouble(0, "TradeAi_SL", OBJPROP_PRICE, tradeStop);
      ObjectSetInteger(0, "TradeAi_SL", OBJPROP_COLOR, clrRed);
      ObjectSetInteger(0, "TradeAi_SL", OBJPROP_STYLE, STYLE_DASH);
      ObjectCreate(0, "TradeAi_TP", OBJ_HLINE, 0, 0, target);
      ObjectSetDouble(0, "TradeAi_TP", OBJPROP_PRICE, target);
      ObjectSetInteger(0, "TradeAi_TP", OBJPROP_COLOR, clrGreen);
   }
}

bool OwnPosition()
{
   return PositionSelect(_Symbol) && (ulong)PositionGetInteger(POSITION_MAGIC) == InpMagic;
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

void UpdateTrailingStop()
{
   const datetime closedBar = iTime(_Symbol, _Period, 1);
   if(closedBar == 0 || closedBar == lastManagedBar || !OrdersEnabled() || !OwnPosition())
      return;
   lastManagedBar = closedBar;
   const double entry = PositionGetDouble(POSITION_PRICE_OPEN);
   const bool bullish = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY;
   const double target = PositionGetDouble(POSITION_TP);
   const double oldStop = PositionGetDouble(POSITION_SL);
   const double tick = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   const double initialRisk = target > 0 ? MathAbs(target - entry) / InpRewardRisk : 0;
   const double close = iClose(_Symbol, _Period, 1);
   const double favorableR = initialRisk > 0 ? (bullish ? close - entry : entry - close) / initialRisk : 0;
   if(tick <= 0 || initialRisk <= 0 || favorableR < InpBreakEvenAtR) return;
   const double clearance = MathMax(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL),
                                    SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL)) * _Point;
   double rawStop = bullish ? entry + initialRisk * InpBreakEvenLockR :
                              entry - initialRisk * InpBreakEvenLockR;
   const double atr = CurrentATR();
   if(favorableR >= InpTrailStartR && atr > 0)
   {
      const double chandelier = bullish ? close - atr * InpTrailATR : close + atr * InpTrailATR;
      rawStop = bullish ? MathMax(rawStop, chandelier) : MathMin(rawStop, chandelier);
   }
   MqlTick quote;
   if(!SymbolInfoTick(_Symbol, quote)) return;
   rawStop = bullish ? MathMin(rawStop, quote.bid - clearance - tick) :
                       MathMax(rawStop, quote.ask + clearance + tick);
   const double stop = NormalizeDouble((bullish ? MathFloor(rawStop / tick) :
                                                 MathCeil(rawStop / tick)) * tick, _Digits);
   const double improvement = bullish ? stop - oldStop : oldStop - stop;
   if(stop <= 0 || (oldStop > 0 && improvement + tick * 1e-6 < tick) ||
      (target > 0 && (bullish ? stop >= target : stop <= target)))
      return;
   const ulong ticket = (ulong)PositionGetInteger(POSITION_TICKET);
   if(trade.PositionModify(ticket, stop, target) && trade.ResultRetcode() == TRADE_RETCODE_DONE)
   {
      ObjectSetDouble(0, "TradeAi_SL", OBJPROP_PRICE, stop);
      PrintFormat("TradeAi TRAIL_UPDATED | ticket=%I64u | SL %.*f -> %.*f | TP=%.*f",
                  ticket, _Digits, oldStop, _Digits, stop, _Digits, target);
   }
   else
      Print("TradeAi TRAIL_REJECTED | ticket=", ticket, " | retcode=", trade.ResultRetcode(),
            " | ", trade.ResultRetcodeDescription());
}

void CloseTrade_AtTP(const double net) { Print("TradeAi take profit. Net deal P&L: ", net); }
void CloseTrade_AtSL(const double net) { Print("TradeAi stop loss. Net deal P&L: ", net); }

#include "StrategyReports.mqh"

int OnInit()
{
   string invalid = "";
   if(InpRiskPercent <= 0 || InpRiskPercent > 10)
      invalid = "InpRiskPercent must be > 0 and <= 10.0; received " + DoubleToString(InpRiskPercent, 2);
   else if(InpATRPeriod < 2)
      invalid = "InpATRPeriod must be >= 2; received " + IntegerToString(InpATRPeriod);
   else if(InpStopATRBuffer < 0)
      invalid = "InpStopATRBuffer must be >= 0; received " + DoubleToString(InpStopATRBuffer, 2);
   else if(InpMinStopATR <= 0)
      invalid = "InpMinStopATR must be > 0; received " + DoubleToString(InpMinStopATR, 2);
   else if(InpMaxStopATR < InpMinStopATR)
      invalid = "InpMaxStopATR must be >= InpMinStopATR";
   else if(InpRewardRisk < 1)
      invalid = "InpRewardRisk must be >= 1.0; received " + DoubleToString(InpRewardRisk, 2);
   else if(InpBreakEvenAtR <= 0)
      invalid = "InpBreakEvenAtR must be > 0; received " + DoubleToString(InpBreakEvenAtR, 2);
   else if(InpBreakEvenLockR < 0 || InpBreakEvenLockR >= InpBreakEvenAtR)
      invalid = "InpBreakEvenLockR must be >= 0 and < InpBreakEvenAtR";
   else if(InpTrailStartR < InpBreakEvenAtR)
      invalid = "InpTrailStartR must be >= InpBreakEvenAtR";
   else if(InpTrailATR <= 0)
      invalid = "InpTrailATR must be > 0; received " + DoubleToString(InpTrailATR, 2);
   if(invalid != "")
   {
      Print("TradeAi INVALID_INPUT | ", invalid);
      return INIT_PARAMETERS_INCORRECT;
   }
   atrHandle = iATR(_Symbol, _Period, InpATRPeriod);
   if(atrHandle == INVALID_HANDLE) return INIT_FAILED;
   trade.SetExpertMagicNumber(InpMagic);
   trade.SetDeviationInPoints(10);
   trade.SetTypeFillingBySymbol(_Symbol);
   ObjectsDeleteAll(0, "TradeAi_");
   if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_VISUAL_MODE))
      ChartSetInteger(0, CHART_SHOW_GRID, false);
   Print("TradeAi START | tester=", MQLInfoInteger(MQL_TESTER), " | orders=", OrdersEnabled(),
         " | strict confluence=", InpRequireConfluence, " | detailed chart=", InpShowAnalysis,
         " | ATR period=", InpATRPeriod, " | SL ATR range=", InpMinStopATR,
         "-", InpMaxStopATR, " | target R=", InpRewardRisk,
         " | BE R=", InpBreakEvenAtR, " | trail R=", InpTrailStartR);
   started = TimeCurrent();
   peakEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   TrackTradingStats();
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   if(atrHandle != INVALID_HANDLE) IndicatorRelease(atrHandle);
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
   ProcessStructure(InpSwingLength);
   UpdateTrailingStop();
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

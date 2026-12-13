#ifndef TRADEAI_EXPERT
input string InpBOSSound = "alert.wav";
input bool InpShowAnalysis = false;
input bool InpAnalysisAlerts = false;
input bool InpRequireConfluence = true;
#else
const string InpBOSSound = "alert.wav";
const bool InpShowAnalysis = false;
const bool InpAnalysisAlerts = false;
const bool InpRequireConfluence = false;
#endif
#include "OrderBlocks.mqh"

int g_MarketTrend = 0;
bool g_BullishBOS = false, g_BearishBOS = false;
bool g_BullishCHoCH = false, g_BearishCHoCH = false;
int g_BOSBar = -1, g_BOSBar_Bull = -1, g_BOSBar_Bear = -1;
double g_BOSPrice = 0, g_BOSPrice_Bull = 0, g_BOSPrice_Bear = 0;

void DrawStructureEvent(const string label, const datetime start,
                        const double level, const MqlRates &bar,
                        const double endPrice, const color ink,
                        const ENUM_LINE_STYLE style)
{
   const string name = "TradeAi_" + label + IntegerToString((long)bar.time);
   const bool signal = StringFind(label, "LONG ") == 0 || StringFind(label, "SHORT ") == 0;
   if(!InpShowAnalysis && !signal) return;
   if(signal && !InpShowAnalysis)
   {
      ObjectDelete(0, "TradeAi_LastSignal");
      ObjectDelete(0, "TradeAi_LastSignalText");
      ObjectCreate(0, "TradeAi_LastSignal", StringFind(label, "LONG ") == 0 ?
                   OBJ_ARROW_UP : OBJ_ARROW_DOWN, 0, bar.time, endPrice);
      ObjectSetInteger(0, "TradeAi_LastSignal", OBJPROP_COLOR, ink);
      ObjectCreate(0, "TradeAi_LastSignalText", OBJ_TEXT, 0, bar.time, endPrice);
      ObjectSetInteger(0, "TradeAi_LastSignalText", OBJPROP_ANCHOR,
                       StringFind(label, "LONG ") == 0 ? ANCHOR_RIGHT_UPPER : ANCHOR_RIGHT_LOWER);
      ObjectSetInteger(0, "TradeAi_LastSignalText", OBJPROP_COLOR, ink);
      ObjectSetString(0, "TradeAi_LastSignalText", OBJPROP_TEXT, label);
      return;
   }
   if(ObjectCreate(0, name, OBJ_TREND, 0, start, level, bar.time, endPrice))
   {
      ObjectSetInteger(0, name, OBJPROP_COLOR, ink);
      ObjectSetInteger(0, name, OBJPROP_STYLE, style);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
   }
   if(ObjectCreate(0, name + "_text", OBJ_TEXT, 0, bar.time, endPrice))
   {
      ObjectSetString(0, name + "_text", OBJPROP_TEXT, label);
      ObjectSetInteger(0, name + "_text", OBJPROP_COLOR, ink);
   }
}

bool DetectBullishBOS(const MqlRates &bar, const double level)
{
   return g_MarketTrend == -1 && bar.close > level;
}

bool DetectBearishBOS(const MqlRates &bar, const double level)
{
   return g_MarketTrend == 1 && bar.close < level;
}

void DetectCHoCH(const MqlRates &bar, const double previousHigh,
                 const double previousLow)
{
   g_BullishCHoCH = g_MarketTrend == -1 && bar.high > previousHigh;
   g_BearishCHoCH = g_MarketTrend == 1 && bar.low < previousLow;
}

#include "StrategySignals.mqh"
void HandleSignal(const MqlRates &bar, const bool bullish,
                  const double swingHigh, const double swingLow);

void ProcessStructure(const int lookback)
{
   static datetime processed = 0, bullishTime = 0, bearishTime = 0;
   const datetime closedTime = iTime(_Symbol, _Period, 1);
   if(closedTime == 0 || closedTime == processed || lookback < 1)
      return;

   MqlRates rates[];
   ArraySetAsSeries(rates, true);
   // Replay history to establish trend, then evaluate each newly closed candle.
   const int count = CopyRates(_Symbol, _Period, 1,
                               MathMax(22, lookback + (processed == 0 ? 500 : 1)), rates);
   if(count <= lookback || rates[0].time != closedTime)
      return;
   for(int shift = count - lookback - 1; shift >= 0; --shift)
   {
      if(rates[shift].time <= processed)
         continue;
      int high = shift + 1, low = shift + 1;
      for(int i = shift + 2; i <= shift + lookback; ++i)
      {
         if(rates[i].high > rates[high].high) high = i;
         if(rates[i].low < rates[low].low) low = i;
      }
      const MqlRates bar = rates[shift];
      g_BullishBOS = DetectBullishBOS(bar, rates[high].high);
      g_BearishBOS = DetectBearishBOS(bar, rates[low].low);
      DetectCHoCH(bar, rates[high].high, rates[low].low);

      if(g_BullishBOS || g_BearishBOS)
      {
         const bool bullish = g_BullishBOS;
         g_BOSPrice = bar.close;
         if(bullish) { bullishTime = bar.time; g_BOSPrice_Bull = bar.close; }
         else { bearishTime = bar.time; g_BOSPrice_Bear = bar.close; }
         DrawStructureEvent(bullish ? "BOS \x2191" : "BOS \x2193",
                            rates[bullish ? high : low].time, bar.close, bar,
                            bar.close, bullish ? clrBlue : clrRed, STYLE_SOLID);
         if(InpAnalysisAlerts && shift == 0 && processed != 0)
         {
            Alert(bullish ? "BULLISH BOS DETECTED! Price: " : "BEARISH BOS DETECTED! Price: ",
                  DoubleToString(bar.close, 2));
            PlaySound(InpBOSSound);
         }
      }
      if(g_BullishCHoCH || g_BearishCHoCH)
      {
         if(g_BullishCHoCH)
            DrawStructureEvent("CHoCH", rates[high].time, rates[high].high,
                               bar, bar.high, clrBlue, STYLE_DASH);
         else
            DrawStructureEvent("CHoCH", rates[low].time, rates[low].low,
                               bar, bar.low, clrRed, STYLE_DASH);
         if(InpAnalysisAlerts && shift == 0 && processed != 0)
            Alert("CHANGE OF CHARACTER! New structure established");
      }
      DetectOrderBlockBreakout(bar, shift + 1, InpAnalysisAlerts && shift == 0 && processed != 0);
      if(g_BearishBOS || g_BearishCHoCH) IdentifyBullishOrderBlock(rates[high], bar);
      if(g_BullishBOS || g_BullishCHoCH) IdentifyBearishOrderBlock(rates[low], bar);
      RefreshOrderBlockLevels();
      DetectEqualHighs(rates[high]);
      DetectEqualLows(rates[low]);
      if(shift + 2 < count)
      {
         double delta = 0;
         const int samples = MathMin(20, count - shift - 1);
         for(int i = shift + 1; i <= shift + samples; ++i)
            delta += MathAbs(rates[i].close - rates[i].open) / rates[i].open;
         DetectBullishFVG(bar, rates[shift + 2], delta / samples);
         DetectBearishFVG(bar, rates[shift + 2], delta / samples);
      }
      DetectFVGFill(bar, InpAnalysisAlerts && shift == 0 && processed != 0);
      if(shift == 0)
      {
#ifdef TRADEAI_EXPERT
         if(processed != 0 && (g_BullishBOS || g_BearishBOS))
         {
            signalConfidence = 0;
            HandleSignal(bar, g_BullishBOS, rates[high].high, rates[low].low);
         }
#else
         const bool zonesReady = UpdateAnnualZones(bar);
         if(processed != 0 && zonesReady && GenerateLongSignal(bar))
            HandleSignal(bar, true, rates[high].high, rates[low].low);
         else if(processed != 0 && zonesReady && GenerateShortSignal(bar))
            HandleSignal(bar, false, rates[high].high, rates[low].low);
         else if(processed != 0 && !InpRequireConfluence && (g_BullishBOS || g_BearishBOS))
         {
            signalConfidence = 0;
            HandleSignal(bar, g_BullishBOS, rates[high].high, rates[low].low);
         }
         else if(processed != 0 && InpRequireConfluence &&
                 (g_BullishBOS || g_BearishBOS || g_BullishCHoCH || g_BearishCHoCH))
            Print("TradeAi FILTERED | zones ready=", zonesReady, " | premium=", inPremium,
                  " | discount=", inDiscount, " | equilibrium=", inEquilibrium,
                  " | nearby bullish OB=", NearbyBlock(g_BullishOB_History, bar.close, true),
                  " | nearby bearish OB=", NearbyBlock(g_BearishOB_History, bar.close, false));
#endif
      }
      if(bar.close > rates[high].high) g_MarketTrend = 1;
      else if(bar.close < rates[low].low) g_MarketTrend = -1;
   }
   g_BOSBar_Bull = bullishTime == 0 ? -1 : iBarShift(_Symbol, _Period, bullishTime, true);
   g_BOSBar_Bear = bearishTime == 0 ? -1 : iBarShift(_Symbol, _Period, bearishTime, true);
   g_BOSBar = bullishTime > bearishTime ? g_BOSBar_Bull : g_BOSBar_Bear;
   processed = closedTime;
}

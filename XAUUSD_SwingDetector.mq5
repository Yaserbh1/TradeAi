#property copyright "TradeAi"
#property version   "1.00"
#ifndef TRADEAI_EXPERT
   #property indicator_chart_window
   #property indicator_plots 0
#endif

#ifndef TRADEAI_EXPERT
input int InpSwingLength = 50;
#else
const int InpSwingLength = 50;
#endif

double g_SwingHigh    = 0.0;
double g_SwingLow     = 0.0;
int    g_SwingHighBar = -1;
int    g_SwingLowBar  = -1;

#include "MarketStructure.mqh"

// Configure an OBJ_ARROW as a small, non-selectable dot.
void SetMarkerStyle(const string objectName, const color markerColor)
{
   ObjectSetInteger(0, objectName, OBJPROP_ARROWCODE, 159);
   ObjectSetInteger(0, objectName, OBJPROP_COLOR, markerColor);
   ObjectSetInteger(0, objectName, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, objectName, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, objectName, OBJPROP_SELECTED, false);
   ObjectSetInteger(0, objectName, OBJPROP_HIDDEN, true);
}

void DrawSwingDot(const string prefix,
                  const datetime barTime,
                  const double price,
                  const color markerColor)
{
   const string objectName = prefix + "_" + IntegerToString((long)barTime);

   if(ObjectFind(0, objectName) >= 0)
      return;

   if(ObjectCreate(0, objectName, OBJ_ARROW, 0, barTime, price))
      SetMarkerStyle(objectName, markerColor);
}

// Returns true once when the rolling-window high or low changes.
bool DetectSwings(int swingLength = 50)
{
   static datetime previousSwingHighTime = 0;
   static datetime previousSwingLowTime  = 0;

   if(swingLength < 1 || Bars(_Symbol, _Period) < swingLength)
      return false;

   const int highBar = iHighest(_Symbol, _Period, MODE_HIGH,
                                swingLength, 0);
   const int lowBar  = iLowest(_Symbol, _Period, MODE_LOW,
                               swingLength, 0);

   if(highBar < 0 || lowBar < 0)
      return false;

   g_SwingHighBar = highBar;
   g_SwingLowBar  = lowBar;
   g_SwingHigh    = iHigh(_Symbol, _Period, highBar);
   g_SwingLow     = iLow(_Symbol, _Period, lowBar);

   const datetime swingHighTime = iTime(_Symbol, _Period, highBar);
   const datetime swingLowTime  = iTime(_Symbol, _Period, lowBar);
   bool newSwing = false;

   if(swingHighTime != previousSwingHighTime)
   {
      previousSwingHighTime = swingHighTime;
      if(InpShowAnalysis) DrawSwingDot("SwingHigh", swingHighTime, g_SwingHigh, clrRed);
      if(InpAnalysisAlerts) Alert("New Swing High detected at: " +
            DoubleToString(g_SwingHigh, 2));
      newSwing = true;
   }

   if(swingLowTime != previousSwingLowTime)
   {
      previousSwingLowTime = swingLowTime;
      if(InpShowAnalysis) DrawSwingDot("SwingLow", swingLowTime, g_SwingLow, clrBlue);
      if(InpAnalysisAlerts) Alert("New Swing Low detected at: " +
            DoubleToString(g_SwingLow, 2));
      newSwing = true;
   }

   return newSwing;
}

#ifndef TRADEAI_EXPERT
void HandleSignal(const MqlRates &bar, const bool bullish,
                  const double swingHigh, const double swingLow)
{
   const string label = (bullish ? "LONG " : "SHORT ") +
                        DoubleToString(signalConfidence, 1) + "%";
   DrawStructureEvent(label, bar.time - PeriodSeconds(_Period), bar.close,
                      bar, bar.close, bullish ? clrBlue : clrRed, STYLE_SOLID);
   Alert(label);
   PlaySound(InpBOSSound);
}

int OnInit()
{
   IndicatorSetString(INDICATOR_SHORTNAME, "XAUUSD Swing Detector");
   return INIT_SUCCEEDED;
}

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   DetectSwings(InpSwingLength);
   ProcessStructure(InpSwingLength);
   return rates_total;
}
#endif

struct FairValueGap
{
   datetime formed, filled;
   double top, bottom;
   bool strong, bullish;
};
FairValueGap gaps[];
bool g_BullishFVG_Filled, g_BearishFVG_Filled;
double g_FVGFill_Price;
datetime g_FVGFill_Time;
double equalHighs[3], equalLows[3];
double rangeHigh, rangeLow, equilibrium;
bool inPremium, inDiscount, inEquilibrium;
double signalConfidence;

void PaintZone(const string name, const datetime start, const datetime end,
               const double top, const double bottom, const color ink)
{
   if(!InpShowAnalysis) return;
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, start, top, end, bottom);
   ObjectMove(0, name, 0, start, top);
   ObjectMove(0, name, 1, end, bottom);
   ObjectSetInteger(0, name, OBJPROP_COLOR, ink);
   ObjectSetInteger(0, name, OBJPROP_FILL, true);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
}

void RecordFVG(const MqlRates &recent, const MqlRates &old,
               const bool bullish, const double meanDelta)
{
   FairValueGap gap;
   gap.formed = recent.time;
   gap.filled = 0;
   gap.bullish = bullish;
   gap.top = bullish ? recent.low : old.low;
   gap.bottom = bullish ? old.high : recent.high;
   const double delta = (recent.close - recent.open) / recent.open;
   gap.strong = (bullish ? delta : -delta) > 2 * meanDelta;
   const int count = ArraySize(gaps);
   if(ArrayResize(gaps, count + 1) == count + 1) gaps[count] = gap;
}

void DetectBullishFVG(const MqlRates &recent, const MqlRates &old, const double mean)
{
   if(recent.low > old.high) RecordFVG(recent, old, true, mean);
}

void DetectBearishFVG(const MqlRates &recent, const MqlRates &old, const double mean)
{
   if(recent.high < old.low) RecordFVG(recent, old, false, mean);
}

void DetectFVGFill(const MqlRates &bar, const bool notify)
{
   g_BullishFVG_Filled = g_BearishFVG_Filled = false;
   for(int i = ArraySize(gaps) - 1; i >= 0; --i)
   {
      const string name = "TradeAi_FVG_" + IntegerToString((long)gaps[i].formed);
      if(gaps[i].filled != 0)
      {
         if(iBarShift(_Symbol, _Period, gaps[i].filled, true) -
            iBarShift(_Symbol, _Period, bar.time, true) >= 20)
         {
            ObjectDelete(0, name);
            ArrayRemove(gaps, i, 1);
         }
         continue;
      }
      const bool filled = gaps[i].formed < bar.time &&
                          (gaps[i].bullish ? bar.low <= gaps[i].bottom : bar.high >= gaps[i].top);
      PaintZone(name, gaps[i].formed, bar.time + PeriodSeconds(_Period),
                gaps[i].top, gaps[i].bottom, gaps[i].bullish ? clrPaleGreen : clrLightPink);
      if(InpShowAnalysis) ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DASH);
      if(!filled) continue;
      gaps[i].filled = bar.time;
      if(gaps[i].bullish) g_BullishFVG_Filled = true;
      else g_BearishFVG_Filled = true;
      g_FVGFill_Time = bar.time;
      g_FVGFill_Price = bar.close;
      if(InpShowAnalysis) ObjectSetInteger(0, name, OBJPROP_FILL, false);
      if(notify)
      {
         Alert("FVG FILLED! Price is now: ", DoubleToString(bar.close, 2));
         PlaySound(InpBOSSound);
      }
   }
}

bool RecordEqual(const MqlRates &current, MqlRates &previous, const bool high,
                 double &history[])
{
   if(previous.time == current.time) return false;
   const double price = high ? current.high : current.low;
   const double old = high ? previous.high : previous.low;
   const bool equal = previous.time != 0 && MathAbs(price - old) < price * 0.001;
   if(equal)
   {
      history[2] = history[1];
      history[1] = history[0];
      history[0] = (price + old) / 2;
      if(!InpShowAnalysis) { previous = current; return true; }
      const string label = high ? "EQH" : "EQL";
      DrawStructureEvent(label, previous.time, history[0], current,
                         history[0], high ? clrRed : clrBlue, STYLE_DOT);
      ObjectSetInteger(0, "TradeAi_" + label + IntegerToString((long)current.time),
                       OBJPROP_RAY_RIGHT, false);
      const string dot = "TradeAi_" + label + "_dot_";
      const string first = dot + IntegerToString((long)previous.time);
      const string second = dot + IntegerToString((long)current.time);
      if(ObjectCreate(0, first, OBJ_ARROW, 0, previous.time, old))
      {
         ObjectSetInteger(0, first, OBJPROP_ARROWCODE, 159);
         ObjectSetInteger(0, first, OBJPROP_COLOR, high ? clrRed : clrBlue);
      }
      if(ObjectCreate(0, second, OBJ_ARROW, 0, current.time, price))
      {
         ObjectSetInteger(0, second, OBJPROP_ARROWCODE, 159);
         ObjectSetInteger(0, second, OBJPROP_COLOR, high ? clrRed : clrBlue);
      }
   }
   previous = current;
   return equal;
}

bool DetectEqualHighs(const MqlRates &swing)
{
   static MqlRates previous;
   return RecordEqual(swing, previous, true, equalHighs);
}

bool DetectEqualLows(const MqlRates &swing)
{
   static MqlRates previous;
   return RecordEqual(swing, previous, false, equalLows);
}

void IdentifyPremiumZone(const datetime start, const datetime end, const double price)
{
   inPremium = price > equilibrium && price <= rangeHigh;
   PaintZone("TradeAi_PREMIUM", start, end, rangeHigh, equilibrium, clrMistyRose);
}

void IdentifyDiscountZone(const datetime start, const datetime end, const double price)
{
   inDiscount = price >= rangeLow && price < equilibrium;
   PaintZone("TradeAi_DISCOUNT", start, end, equilibrium, rangeLow, clrAliceBlue);
}

void IdentifyEquilibriumZone(const datetime start, const datetime end, const double price)
{
   equilibrium = (rangeHigh + rangeLow) / 2;
   inEquilibrium = MathAbs(price - equilibrium) <= equilibrium * 0.005;
   PaintZone("TradeAi_EQ", start, end, equilibrium * 1.005, equilibrium * 0.995, clrSilver);
}

bool UpdateAnnualZones(const MqlRates &bar)
{
   const int day = iBarShift(_Symbol, PERIOD_D1, bar.time, false);
   if(day < 0) return false;
   MqlRates daily[];
   if(CopyRates(_Symbol, PERIOD_D1, day + 1, 260, daily) != 260) return false;
   rangeHigh = daily[0].high;
   rangeLow = daily[0].low;
   for(int i = 1; i < 260; ++i)
   {
      rangeHigh = MathMax(rangeHigh, daily[i].high);
      rangeLow = MathMin(rangeLow, daily[i].low);
   }
   const datetime end = bar.time + PeriodSeconds(_Period) * 5;
   IdentifyEquilibriumZone(daily[0].time, end, bar.close);
   IdentifyPremiumZone(daily[0].time, end, bar.close);
   IdentifyDiscountZone(daily[0].time, end, bar.close);
   return true;
}

bool NearbyBlock(const OrderBlock &zones[], const double price, const bool bullish)
{
   for(int i = ArraySize(zones) - 1; i >= 0; --i)
      if(zones[i].active && (bullish ? price > zones[i].bottom : price < zones[i].top) &&
         price >= zones[i].bottom - price * 0.001 && price <= zones[i].top + price * 0.001)
         return true;
   return false;
}

bool NearStrongGap(const double price, const bool bullish)
{
   for(int i = ArraySize(gaps) - 1; i >= 0; --i)
      if(gaps[i].filled == 0 && gaps[i].bullish == bullish && gaps[i].strong &&
         MathAbs(price - (bullish ? gaps[i].bottom : gaps[i].top)) < price * 0.001)
         return true;
   return false;
}

bool GenerateLongSignal(const MqlRates &bar)
{
   if(!(g_BullishBOS || g_BullishCHoCH) || !inDiscount || inEquilibrium ||
      !NearbyBlock(g_BullishOB_History, bar.close, true)) return false;
   signalConfidence = 60 + (NearStrongGap(bar.close, true) ? 20 : 0) +
                      (MathAbs(bar.low - equalLows[0]) < bar.close * 0.001 &&
                       bar.close > equalLows[0] ? 20 : 0);
   return true;
}

bool GenerateShortSignal(const MqlRates &bar)
{
   if(!(g_BearishBOS || g_BearishCHoCH) || !inPremium || inEquilibrium ||
      !NearbyBlock(g_BearishOB_History, bar.close, false)) return false;
   signalConfidence = 60 + (NearStrongGap(bar.close, false) ? 20 : 0) +
                      (MathAbs(bar.high - equalHighs[0]) < bar.close * 0.001 &&
                       bar.close < equalHighs[0] ? 20 : 0);
   return true;
}

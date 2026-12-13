struct OrderBlock
{
   datetime formed;
   double top, bottom;
   bool active;
};

OrderBlock g_BullishOB_History[], g_BearishOB_History[];
bool g_BullishOB_Broken, g_BearishOB_Broken;
bool g_BullishOB_Active, g_BearishOB_Active;
double g_BullishOB_Top, g_BullishOB_Bottom, g_BearishOB_Top, g_BearishOB_Bottom;
double g_OB_BreakoutPrice;
int g_OB_BreakoutBar = -1;

string OrderBlockName(const OrderBlock &zone, const bool bullish)
{
   return (bullish ? "TradeAi_BullishOB_" : "TradeAi_BearishOB_") +
          IntegerToString((long)zone.formed);
}

void AddOrderBlock(OrderBlock &history[], const MqlRates &source,
                   const MqlRates &bar, const bool bullish)
{
   const int count = ArraySize(history);
   for(int i = 0; i < count; ++i)
      if(history[i].formed == source.time) return;
   if(count == 5)
   {
      const string oldName = OrderBlockName(history[0], bullish);
      ObjectDelete(0, oldName);
      ObjectDelete(0, oldName + "_label");
      for(int i = 1; i < count; ++i) history[i - 1] = history[i];
   }
   else if(ArrayResize(history, count + 1) != count + 1) return;

   OrderBlock zone;
   zone.formed = source.time;
   zone.top = source.high;
   zone.bottom = source.low;
   zone.active = true;
   history[ArraySize(history) - 1] = zone;
   if(!InpShowAnalysis) return;
   const string name = OrderBlockName(zone, bullish);
   ObjectCreate(0, name, OBJ_RECTANGLE, 0, zone.formed, zone.top, bar.time, zone.bottom);
   ObjectSetInteger(0, name, OBJPROP_COLOR, bullish ? clrLightBlue : clrLightPink);
   ObjectSetInteger(0, name, OBJPROP_FILL, true);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectCreate(0, name + "_label", OBJ_TEXT, 0, bar.time, (zone.top + zone.bottom) / 2);
   ObjectSetString(0, name + "_label", OBJPROP_TEXT, bullish ? "BullishOB" : "BearishOB");
   ObjectSetInteger(0, name + "_label", OBJPROP_ANCHOR, ANCHOR_CENTER);
}

void IdentifyBullishOrderBlock(const MqlRates &source, const MqlRates &bar)
{
   AddOrderBlock(g_BullishOB_History, source, bar, true);
}

void IdentifyBearishOrderBlock(const MqlRates &source, const MqlRates &bar)
{
   AddOrderBlock(g_BearishOB_History, source, bar, false);
}

bool LatestActiveBlock(const OrderBlock &zones[], double &top, double &bottom)
{
   top = bottom = 0;
   for(int i = ArraySize(zones) - 1; i >= 0; --i)
   {
      if(!zones[i].active) continue;
      top = zones[i].top;
      bottom = zones[i].bottom;
      return true;
   }
   return false;
}

void RefreshOrderBlockLevels()
{
   g_BullishOB_Active = LatestActiveBlock(g_BullishOB_History, g_BullishOB_Top, g_BullishOB_Bottom);
   g_BearishOB_Active = LatestActiveBlock(g_BearishOB_History, g_BearishOB_Top, g_BearishOB_Bottom);
}

bool UpdateOrderBlocks(OrderBlock &history[], const MqlRates &bar,
                       const bool bullish, const bool notify)
{
   bool broken = false;
   for(int i = 0; i < ArraySize(history); ++i)
   {
      if(!history[i].active) continue;
      const string name = OrderBlockName(history[i], bullish);
      const datetime middle = history[i].formed + (bar.time - history[i].formed) / 2;
      if(InpShowAnalysis)
      {
         ObjectMove(0, name, 1, bar.time, history[i].bottom);
         ObjectMove(0, name + "_label", 0, middle, (history[i].top + history[i].bottom) / 2);
      }
      if(bullish ? bar.close >= history[i].bottom : bar.close <= history[i].top)
         continue;
      history[i].active = false;
      broken = true;
      if(notify) Alert("ORDER BLOCK BROKEN! Price: ", DoubleToString(bar.close, 2));
      if(!InpShowAnalysis) continue;
      ObjectSetInteger(0, name, OBJPROP_FILL, false);
      const ENUM_OBJECT arrow = bullish ? OBJ_ARROW_DOWN : OBJ_ARROW_UP;
      ObjectCreate(0, name + "_break", arrow, 0, bar.time, bar.close);
      ObjectSetInteger(0, name + "_break", OBJPROP_COLOR, bullish ? clrRed : clrBlue);
   }
   return broken;
}

void DetectOrderBlockBreakout(const MqlRates &bar, const int shift, const bool notify)
{
   g_BullishOB_Broken = UpdateOrderBlocks(g_BullishOB_History, bar, true, notify);
   g_BearishOB_Broken = UpdateOrderBlocks(g_BearishOB_History, bar, false, notify);
   if(g_BullishOB_Broken || g_BearishOB_Broken)
   {
      g_OB_BreakoutPrice = bar.close;
      g_OB_BreakoutBar = shift;
   }
}

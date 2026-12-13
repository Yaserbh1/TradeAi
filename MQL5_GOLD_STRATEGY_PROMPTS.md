# 🏆 MQL5 Gold Trading Bot - Complete Strategy Prompts
## Based on SMC & ICT Pine Script Analysis

---

# 📌 STEP 1: SWING DETECTION & MARKET STRUCTURE
## تشخیص نوسان‌ها و ساختار بازار

### **PROMPT 1.1: Swing High/Low Detection Function**

```
Create a function in MQL5 that detects swing highs and swing lows on XAUUSD (Gold).

Requirements:
1. Function name: DetectSwings()
2. Parameters:
   - int swingLength = 50 (lookback period for swing detection)
   
3. Logic:
   a) Calculate the highest close in the last 50 bars: SwingHigh = Highest(High, swingLength)
   b) Calculate the lowest close in the last 50 bars: SwingLow = Lowest(Low, swingLength)
   c) Store current SwingHigh and SwingLow in global variables: g_SwingHigh, g_SwingLow
   d) Store the bar index of SwingHigh and SwingLow: g_SwingHighBar, g_SwingLowBar
   
4. Return:
   - bool: true if a new swing was detected this bar, false otherwise
   
5. Display on chart:
   - Draw a blue dot at each swing low position
   - Draw a red dot at each swing high position
   - Use SetMarkerStyle() to display the dots

6. Alert condition:
   - Alert("New Swing High detected at: " + DoubleToString(SwingHigh, 2))
   - Alert("New Swing Low detected at: " + DoubleToString(SwingLow, 2))
```

**توضیح فارسی:**
این تابع باید:
- آخرین **50 شمع** را بررسی کند و **بالاترین قیمت** (Swing High) و **پایین‌ترین قیمت** (Swing Low) را پیدا کند
- هر بار که یک Swing جدید تشخیص داده شود، آن را روی چارت با **نقطه رنگی** نمایش دهد
- **موقعیت و قیمت** هر Swing را ذخیره کند تا در مراحل بعدی استفاده شود

---

### **PROMPT 1.2: Market Structure Determination**

```
Create a function in MQL5 that determines the current market structure on XAUUSD.

Requirements:
1. Function name: DetermineMarketStructure()
2. Use the swing highs and lows from DetectSwings()
3. Logic:
   a) IF Close > g_SwingHigh (from last swing):
      - Market Structure = BULLISH (value: 1)
      - Set g_MarketTrend = 1
   
   b) ELSE IF Close < g_SwingLow (from last swing):
      - Market Structure = BEARISH (value: -1)
      - Set g_MarketTrend = -1
   
   c) ELSE:
      - Maintain previous structure
      - Set g_MarketTrend = g_MarketTrend (unchanged)

4. Store results in global variables:
   - g_MarketTrend (1 for bullish, -1 for bearish)
   - g_StructureChangeBar (bar index where structure changed)

5. Visual representation on chart:
   - If Bullish: Paint candle borders in BLUE
   - If Bearish: Paint candle borders in RED
   - Use BarsBetween() to show bars since structure change
   - Display label: "BULLISH" or "BEARISH" at current price level
```

**توضیح فارسی:**
این تابع باید:
- تعیین کند که **بازار حالا صعودی است یا نزولی**
- اگر قیمت بالاتر از آخرین Swing High بود → **صعودی (1)**
- اگر قیمت پایین‌تر از آخرین Swing Low بود → **نزولی (-1)**
- **رنگ شمع‌ها** را تغییر دهد تا روند فعلی مشخص شود
- تعداد شمع‌های سپری شده از تغییر ساختار را نمایش دهد

---

# 📌 STEP 2: BREAK OF STRUCTURE (BOS) & CHANGE OF CHARACTER (CHoCH)
## تشخیص شکست ساختار و تغییر کاراکتر

### **PROMPT 2.1: Detect Bullish BOS (Break of Structure)**

```
Create a function in MQL5 that detects Bullish Break of Structure on XAUUSD.

Requirements:
1. Function name: DetectBullishBOS()
2. Logic:
   a) IF g_MarketTrend was previously BEARISH (-1):
      - AND current Close > g_SwingHigh (breaking above previous swing high)
      - Then: Bullish BOS detected
      - Set g_BullishBOS = true
      - Set g_BOSBar = current bar index
      - Set g_BOSPrice = current Close price

   b) IF g_MarketTrend was already BULLISH (1):
      - This is NOT a BOS, it's a continuation
      - Set g_BullishBOS = false

3. Alert & Display:
   - Draw a solid BLUE LINE from SwingHigh to current bar at the BOS price
   - Add label: "BOS ↑" with arrow pointing UP
   - Alert: "BULLISH BOS DETECTED! Price: " + DoubleToString(Close, 2)
   - Play sound alert (metal bell sound)

4. Store for later use:
   - g_BullishBOS (bool)
   - g_BOSPrice_Bull (double)
   - g_BOSBar_Bull (int)
```

**توضیح فارسی:**
این تابع شناسایی می‌کند که:
- وقتی بازار از **نزول به صعود** تغییر می‌کند و **قیمت بالای آخرین Swing High** می‌رود
- این یک **BOS صعودی** است و فرصت خریدی فراهم می‌کند
- این لحظه را روی چارت مشخص می‌کند و **هشدار** می‌دهد

---

### **PROMPT 2.2: Detect Bearish BOS (Break of Structure)**

```
Create a function in MQL5 that detects Bearish Break of Structure on XAUUSD.

Requirements:
1. Function name: DetectBearishBOS()
2. Logic:
   a) IF g_MarketTrend was previously BULLISH (1):
      - AND current Close < g_SwingLow (breaking below previous swing low)
      - Then: Bearish BOS detected
      - Set g_BearishBOS = true
      - Set g_BOSBar = current bar index
      - Set g_BOSPrice = current Close price

   b) IF g_MarketTrend was already BEARISH (-1):
      - This is NOT a BOS, it's a continuation
      - Set g_BearishBOS = false

3. Alert & Display:
   - Draw a solid RED LINE from SwingLow to current bar at the BOS price
   - Add label: "BOS ↓" with arrow pointing DOWN
   - Alert: "BEARISH BOS DETECTED! Price: " + DoubleToString(Close, 2)
   - Play sound alert (metal bell sound)

4. Store for later use:
   - g_BearishBOS (bool)
   - g_BOSPrice_Bear (double)
   - g_BOSBar_Bear (int)
```

**توضیح فارسی:**
این تابع شناسایی می‌کند که:
- وقتی بازار از **صعود به نزول** تغییر می‌کند و **قیمت پایین‌تر از آخرین Swing Low** می‌رود
- این یک **BOS نزولی** است و فرصت فروشی فراهم می‌کند
- این لحظه را روی چارت مشخص می‌کند و **هشدار** می‌دهد

---

### **PROMPT 2.3: Detect Change of Character (CHoCH)**

```
Create a function in MQL5 that detects Change of Character (CHoCH) on XAUUSD.

Requirements:
1. Function name: DetectCHoCH()
2. Logic for Bullish CHoCH:
   a) IF g_MarketTrend = BEARISH (-1):
      - AND the current Swing High > the previous Swing High (HH - Higher High)
      - Then: Bullish CHoCH detected
      - Set g_BullishCHoCH = true
      
3. Logic for Bearish CHoCH:
   a) IF g_MarketTrend = BULLISH (1):
      - AND the current Swing Low < the previous Swing Low (LL - Lower Low)
      - Then: Bearish CHoCH detected
      - Set g_BearishCHoCH = true

4. Display on chart:
   - For Bullish CHoCH: Draw DASHED BLUE LINE (diagonal from old to new swing high)
   - For Bearish CHoCH: Draw DASHED RED LINE (diagonal from old to new swing low)
   - Add label: "CHoCH" with text color matching the trend
   - Alert: "CHANGE OF CHARACTER! New structure established"

5. Difference from BOS:
   - BOS: Price breaks the PREVIOUS swing high/low
   - CHoCH: Price creates a NEW higher high or lower low (stronger reversal)
   - Store both g_BullishCHoCH and g_BearishCHoCH as bool
```

**توضیح فارسی:**
این تابع تشخیص می‌دهد که:
- **CHoCH قوی‌تر از BOS** است - یعنی نه تنها بازار جهت تغییر داد، بلکه یک **High یا Low جدید** ایجاد کرد
- در صعود: **Swing High جدید > Swing High قبلی** = HH (Higher High)
- در نزول: **Swing Low جدید < Swing Low قبلی** = LL (Lower Low)
- این نشانگر **تغییر قوی‌تر در ترند** است

---

# 📌 STEP 3: ORDER BLOCKS (INSTITUTIONAL TRADING ZONES)
## شناسایی بلوک‌های سفارش‌دهندگان نهادی

### **PROMPT 3.1: Identify Bullish Order Block**

```
Create a function in MQL5 that identifies Bullish Order Blocks on XAUUSD.

Requirements:
1. Function name: IdentifyBullishOrderBlock()
2. When to Create OB:
   - After a Bearish BOS or CHoCH is detected
   - Look at the candles that formed BEFORE the bearish move started
   - Find the HIGHEST HIGH candle (or range of candles) in that zone
   
3. Order Block Parameters:
   a) OB_Top = High of the highest candle in the rejection zone
   b) OB_Bottom = Low of that same candle (or the lowest point of the zone)
   c) OB_FormationBar = bar index where OB was formed
   
4. Bullish OB Characteristics:
   - Represents where INSTITUTIONAL BUYERS previously purchased
   - Later, price was pushed down (bearish candles rejected buyers)
   - When price returns to OB level → Buyers step in again = strong support
   
5. Display on chart:
   - Draw LIGHT BLUE RECTANGLE from OB_Bottom to OB_Top
   - Extend rectangle to the right until price breaks it
   - Add label: "BullishOB" at the center of rectangle
   - Use semi-transparent fill (opacity: 30%)
   - Border color: BLUE (solid line)
   
6. Store results:
   - g_BullishOB_Top (double)
   - g_BullishOB_Bottom (double)
   - g_BullishOB_Active (bool)
   - Array: g_BullishOB_History[] (keep last 5 order blocks)
```

**توضیح فارسی:**
این تابع باید:
- **نقاطی را پیدا کند که بازار قبل از نزول قوی خریدار داشت**
- این‌ها جایی‌ هستند که **نهادها سفارش‌های خریدی شان را ثبت کردند**
- وقتی قیمت دوباره به این **ناحیه برگردد** → خریداران دوباره دخالت می‌کنند = **حمایت قوی**
- این **ناحیه را با یک مستطیل آبی روشن** روی چارت نمایش دهید

---

### **PROMPT 3.2: Identify Bearish Order Block**

```
Create a function in MQL5 that identifies Bearish Order Blocks on XAUUSD.

Requirements:
1. Function name: IdentifyBearishOrderBlock()
2. When to Create OB:
   - After a Bullish BOS or CHoCH is detected
   - Look at the candles that formed BEFORE the bullish move started
   - Find the LOWEST LOW candle (or range of candles) in that zone
   
3. Order Block Parameters:
   a) OB_Top = High of that candle (or the highest point of the zone)
   b) OB_Bottom = Low of the lowest candle in the rejection zone
   c) OB_FormationBar = bar index where OB was formed
   
4. Bearish OB Characteristics:
   - Represents where INSTITUTIONAL SELLERS previously shorted
   - Later, price was pushed up (bullish candles rejected sellers)
   - When price returns to OB level → Sellers step in again = strong resistance
   
5. Display on chart:
   - Draw LIGHT RED RECTANGLE from OB_Bottom to OB_Top
   - Extend rectangle to the right until price breaks it
   - Add label: "BearishOB" at the center of rectangle
   - Use semi-transparent fill (opacity: 30%)
   - Border color: RED (solid line)
   
6. Store results:
   - g_BearishOB_Top (double)
   - g_BearishOB_Bottom (double)
   - g_BearishOB_Active (bool)
   - Array: g_BearishOB_History[] (keep last 5 order blocks)
```

**توضیح فارسی:**
این تابع باید:
- **نقاطی را پیدا کند که بازار قبل از صعود قوی فروشنده داشت**
- این‌ها جایی‌هستند که **نهادها سفارش‌های فروشی شان را ثبت کردند**
- وقتی قیمت دوباره به این **ناحیه برگردد** → فروشندگان دوباره دخالت می‌کنند = **مقاومت قوی**
- این **ناحیه را با یک مستطیل قرمز روشن** روی چارت نمایش دهید

---

### **PROMPT 3.3: Order Block Breakout Detection**

```
Create a function in MQL5 that detects when price breaks an Order Block.

Requirements:
1. Function name: DetectOrderBlockBreakout()
2. Bullish OB Breakout:
   - IF Close < g_BullishOB_Bottom:
     - Bullish Order Block is BROKEN
     - Institutional buyers failed to defend this level
     - Set g_BullishOB_Broken = true
     - Set g_OB_BreakoutBar = current bar
     - Remove from active OB list (move to history)

3. Bearish OB Breakout:
   - IF Close > g_BearishOB_Top:
     - Bearish Order Block is BROKEN
     - Institutional sellers failed to defend this level
     - Set g_BearishOB_Broken = true
     - Set g_OB_BreakoutBar = current bar
     - Remove from active OB list (move to history)

4. Alert & Display:
   - Alert: "ORDER BLOCK BROKEN! Price: " + DoubleToString(Close, 2)
   - Change OB rectangle opacity to 70% (more transparent)
   - Remove OB from active list (keep in history array)
   - Draw arrow pointing through OB to show breakout direction

5. Store results:
   - g_BullishOB_Broken (bool)
   - g_BearishOB_Broken (bool)
   - g_OB_BreakoutPrice (double)
```

**توضیح فارسی:**
این تابع تشخیص می‌دهد:
- وقتی **قیمت از Bullish Order Block پایین خارج شود** → خریداران شکست خوردند
- وقتی **قیمت از Bearish Order Block بالا خارج شود** → فروشندگان شکست خوردند
- این **Order Block را غیرفعال کند** و آن را به تاریخچه منتقل کند

---

# 📌 STEP 4: FAIR VALUE GAPS (FVG)
## شناسایی شکاف‌های قیمتی عادلانه

### **PROMPT 4.1: Detect Bullish Fair Value Gap (FVG)**

```
Create a function in MQL5 that detects Bullish Fair Value Gaps on XAUUSD.

Requirements:
1. Function name: DetectBullishFVG()
2. Bullish FVG Formation Conditions:
   - Compare 3 consecutive candles: Candle[i-2], Candle[i-1], Candle[i]
   - IF Low[i] > High[i-2]:
     - There is a GAP between the low of recent candle and high of old candle
     - This gap needs to be FILLED (price will return to fill it)
     - Set g_BullishFVG_Detected = true

3. FVG Price Levels:
   - FVG_Top = Low[i] (recent low, upper boundary of gap)
   - FVG_Middle = (High[i-2] + Low[i]) / 2 (middle of gap)
   - FVG_Bottom = High[i-2] (old high, lower boundary of gap)

4. FVG Strength Filter:
   - Calculate candle delta: (Close[i] - Open[i]) / Open[i] * 100
   - Calculate average historical delta
   - IF delta > average * 2: FVG is STRONG (prioritize for trading)
   - IF delta < average * 2: FVG is WEAK (optional entry)

5. Display on chart:
   - Draw GREEN RECTANGLE from FVG_Bottom to FVG_Top
   - Fill color: Light GREEN (opacity: 40%)
   - Border color: GREEN (dashed line style)
   - Extend rectangle to the right
   - Add label: "FVG↓" pointing downward (indicating price will fill down)
   - When price fills the gap: Delete the rectangle or change to 80% opacity

6. Store results:
   - g_BullishFVG_Top (double)
   - g_BullishFVG_Bottom (double)
   - g_BullishFVG_Active (bool)
   - g_BullishFVG_Strength (enum: STRONG / WEAK)
   - Array: g_BullishFVG_History[]
```

**توضیح فارسی:**
این تابع شناسایی می‌کند:
- وقتی **قیمت از روز قبل فاصله بگذارد** (شکاف بالا)
- این شکاف **باید پر شود** - بازار به آن نقطه برمی‌گردد
- این **نقطه ضعیفی است برای قیمت** و فرصت معاملاتی خوب فراهم می‌کند
- این شکاف را با **مستطیل سبز روشن** نمایش دهید

---

### **PROMPT 4.2: Detect Bearish Fair Value Gap (FVG)**

```
Create a function in MQL5 that detects Bearish Fair Value Gaps on XAUUSD.

Requirements:
1. Function name: DetectBearishFVG()
2. Bearish FVG Formation Conditions:
   - Compare 3 consecutive candles: Candle[i-2], Candle[i-1], Candle[i]
   - IF High[i] < Low[i-2]:
     - There is a GAP between the high of recent candle and low of old candle
     - This gap needs to be FILLED (price will return to fill it)
     - Set g_BearishFVG_Detected = true

3. FVG Price Levels:
   - FVG_Top = Low[i-2] (old low, lower boundary of gap)
   - FVG_Middle = (High[i] + Low[i-2]) / 2 (middle of gap)
   - FVG_Bottom = High[i] (recent high, upper boundary of gap)

4. FVG Strength Filter:
   - Calculate candle delta: ABS(Close[i] - Open[i]) / Open[i] * 100
   - Calculate average historical delta
   - IF delta > average * 2: FVG is STRONG (prioritize for trading)
   - IF delta < average * 2: FVG is WEAK (optional entry)

5. Display on chart:
   - Draw RED RECTANGLE from FVG_Top to FVG_Bottom
   - Fill color: Light RED (opacity: 40%)
   - Border color: RED (dashed line style)
   - Extend rectangle to the right
   - Add label: "FVG↑" pointing upward (indicating price will fill up)
   - When price fills the gap: Delete the rectangle or change to 80% opacity

6. Store results:
   - g_BearishFVG_Top (double)
   - g_BearishFVG_Bottom (double)
   - g_BearishFVG_Active (bool)
   - g_BearishFVG_Strength (enum: STRONG / WEAK)
   - Array: g_BearishFVG_History[]
```

**توضیح فارسی:**
این تابع شناسایی می‌کند:
- وقتی **قیمت از روز قبل فاصله بگذارد** (شکاف پایین)
- این شکاف **باید پر شود** - بازار به آن نقطه برمی‌گردد
- این **نقطه ضعیفی است برای قیمت** و فرصت معاملاتی خوب فراهم می‌کند
- این شکاف را با **مستطیل قرمز روشن** نمایش دهید

---

### **PROMPT 4.3: FVG Fill Detection**

```
Create a function in MQL5 that detects when a Fair Value Gap is filled.

Requirements:
1. Function name: DetectFVGFill()
2. Bullish FVG Fill:
   - IF Low <= g_BullishFVG_Bottom:
     - Bullish FVG is FILLED
     - Set g_BullishFVG_Filled = true
     - Set g_FVGFill_Bar = current bar
     - Remove from active FVG list

3. Bearish FVG Fill:
   - IF High >= g_BearishFVG_Top:
     - Bearish FVG is FILLED
     - Set g_BearishFVG_Filled = true
     - Set g_FVGFill_Bar = current bar
     - Remove from active FVG list

4. Alert & Display:
   - Alert: "FVG FILLED! Price is now: " + DoubleToString(Close, 2)
   - Change FVG rectangle to 80% opacity (nearly invisible)
   - After 20 bars: Delete the FVG rectangle completely
   - Play confirmation sound

5. Trading Signal:
   - IF FVG is filled: This confirms price rejection at this level
   - Now look for NEXT trading opportunity after FVG fill

6. Store results:
   - g_BullishFVG_Filled (bool)
   - g_BearishFVG_Filled (bool)
   - g_FVGFill_Price (double)
   - g_FVGFill_Bar (int)
```

**توضیح فارسی:**
این تابع تشخیص می‌دهد:
- وقتی **شکاف قیمتی پر شود** (قیمت به آن ناحیه برگردد)
- این تایید می‌کند که **نهادها بر این نقطه تمرکز داشتند**
- بعد از پر شدن FVG، **الگوی بعدی** را جستجو کنید

---

# 📌 STEP 5: EQUAL HIGHS & EQUAL LOWS (EQH/EQL)
## شناسایی قله‌ها و دره‌های مساوی

### **PROMPT 5.1: Detect Equal Highs (EQH)**

```
Create a function in MQL5 that detects Equal Highs on XAUUSD.

Requirements:
1. Function name: DetectEqualHighs()
2. EQH Detection Logic:
   - Compare current swing high with previous swing high
   - IF ABS(SwingHigh[i] - SwingHigh[i-1]) < Threshold:
     - Two equal highs are detected
     - Threshold = ATR(200) * 0.1 (or 0.1% of price)
     - Set g_EQH_Detected = true

3. Parameters:
   - g_EQH_Level_1 = first equal high price
   - g_EQH_Level_2 = second equal high price
   - g_EQH_Bar_1 = bar index of first equal high
   - g_EQH_Bar_2 = bar index of second equal high

4. EQH Trading Significance:
   - Equal Highs indicate REJECTION of a price level
   - When price attempts to go higher but stops at same level = weakness
   - Expected move: Price will drop from this level (bearish bias)
   - EQH is often the top of a range or a reversal point

5. Display on chart:
   - Draw DOTTED RED HORIZONTAL LINE through both equal high points
   - Draw small RED CIRCLES at each equal high point
   - Add label: "EQH" (Equal High) at the right side of line
   - Extend line to the right edge of chart
   - Use line style: DOTTED (not solid)

6. Store results:
   - g_EQH_Detected (bool)
   - g_EQH_Price (double)
   - Array: g_EQH_History[] (keep last 3)
```

**توضیح فارسی:**
این تابع شناسایی می‌کند:
- وقتی **قیمت دو بار به یک سطح بالا برسد و رد شود**
- این نشان می‌دهد **نهادها در این سطح فروخته‌اند** (resistance)
- انتظار: **قیمت پایین برخواهد رفت** (سیگنال فروشی)
- این را با **خط نقطه‌چین قرمز** روی چارت نمایش دهید

---

### **PROMPT 5.2: Detect Equal Lows (EQL)**

```
Create a function in MQL5 that detects Equal Lows on XAUUSD.

Requirements:
1. Function name: DetectEqualLows()
2. EQL Detection Logic:
   - Compare current swing low with previous swing low
   - IF ABS(SwingLow[i] - SwingLow[i-1]) < Threshold:
     - Two equal lows are detected
     - Threshold = ATR(200) * 0.1 (or 0.1% of price)
     - Set g_EQL_Detected = true

3. Parameters:
   - g_EQL_Level_1 = first equal low price
   - g_EQL_Level_2 = second equal low price
   - g_EQL_Bar_1 = bar index of first equal low
   - g_EQL_Bar_2 = bar index of second equal low

4. EQL Trading Significance:
   - Equal Lows indicate SUPPORT of a price level
   - When price attempts to go lower but stops at same level = strength
   - Expected move: Price will rise from this level (bullish bias)
   - EQL is often the bottom of a range or a reversal point

5. Display on chart:
   - Draw DOTTED BLUE HORIZONTAL LINE through both equal low points
   - Draw small BLUE CIRCLES at each equal low point
   - Add label: "EQL" (Equal Low) at the right side of line
   - Extend line to the right edge of chart
   - Use line style: DOTTED (not solid)

6. Store results:
   - g_EQL_Detected (bool)
   - g_EQL_Price (double)
   - Array: g_EQL_History[] (keep last 3)
```

**توضیح فارسی:**
این تابع شناسایی می‌کند:
- وقتی **قیمت دو بار به یک سطح پایین برسد و واپس برود**
- این نشان می‌دهد **نهادها در این سطح خریده‌اند** (support)
- انتظار: **قیمت بالا برخواهد رفت** (سیگنال خریدی)
- این را با **خط نقطه‌چین آبی** روی چارت نمایش دهید

---

# 📌 STEP 6: PREMIUM & DISCOUNT ZONES
## شناسایی مناطق گران‌قیمتی و ارزان‌قیمتی

### **PROMPT 6.1: Identify Premium Zone**

```
Create a function in MQL5 that identifies Premium Zone on XAUUSD.

Requirements:
1. Function name: IdentifyPremiumZone()
2. Premium Zone Definition:
   - Calculate: EQ_Level = (Highest_52weeks + Lowest_52weeks) / 2
   - Premium Zone = Area ABOVE EQ_Level (from EQ_Level up to Highest_52weeks)
   - Premium Zone represents prices that are EXPENSIVE or OVERBOUGHT
   - Traders expect price to come DOWN from premium zone

3. Zone Boundaries:
   - g_PremiumZone_Top = Highest(High, 52 weeks * 5 trading days per week)
   - g_PremiumZone_Bottom = EQ_Level
   - If g_PremiumZone_Bottom > g_PremiumZone_Top: 
     - Recalculate using last 260 bars (1 year at daily) or last 10920 (1 year at 4H)

4. Display on chart:
   - Draw LIGHT RED RECTANGLE from g_PremiumZone_Bottom to g_PremiumZone_Top
   - Fill color: RED (opacity: 25%)
   - Border color: RED (dashed line style)
   - Extend rectangle to both past and right edge
   - Add label: "PREMIUM ZONE" at top-right, text color: RED
   - Zone width should indicate zone is "overbought" territory

5. Update Frequency:
   - Recalculate Premium Zone on every bar
   - Update if new 52-week high is broken

6. Store results:
   - g_PremiumZone_Top (double)
   - g_PremiumZone_Bottom (double)
   - g_InPremiumZone (bool) - true if current price in premium
```

**توضیح فارسی:**
این تابع باید:
- **نقطه تعادل قیمت** را محاسبه کند: (بالاترین قیمت 52 هفته + پایین‌ترین قیمت 52 هفته) / 2
- **ناحیه بالای این نقطه** = Premium Zone (قیمت گران و گرانفروخته)
- در این ناحیه، **انتظار: قیمت پایین برخواهد رفت**
- این **ناحیه را با مستطیل قرمز روشن** نمایش دهید

---

### **PROMPT 6.2: Identify Discount Zone**

```
Create a function in MQL5 that identifies Discount Zone on XAUUSD.

Requirements:
1. Function name: IdentifyDiscountZone()
2. Discount Zone Definition:
   - Calculate: EQ_Level = (Highest_52weeks + Lowest_52weeks) / 2
   - Discount Zone = Area BELOW EQ_Level (from EQ_Level down to Lowest_52weeks)
   - Discount Zone represents prices that are CHEAP or OVERSOLD
   - Traders expect price to come UP from discount zone

3. Zone Boundaries:
   - g_DiscountZone_Bottom = Lowest(Low, 52 weeks * 5 trading days per week)
   - g_DiscountZone_Top = EQ_Level
   - If g_DiscountZone_Bottom > g_DiscountZone_Top: 
     - Recalculate using last 260 bars (1 year at daily) or last 10920 (1 year at 4H)

4. Display on chart:
   - Draw LIGHT BLUE RECTANGLE from g_DiscountZone_Bottom to g_DiscountZone_Top
   - Fill color: BLUE (opacity: 25%)
   - Border color: BLUE (dashed line style)
   - Extend rectangle to both past and right edge
   - Add label: "DISCOUNT ZONE" at bottom-right, text color: BLUE
   - Zone width should indicate zone is "oversold" territory

5. Update Frequency:
   - Recalculate Discount Zone on every bar
   - Update if new 52-week low is broken

6. Store results:
   - g_DiscountZone_Bottom (double)
   - g_DiscountZone_Top (double)
   - g_InDiscountZone (bool) - true if current price in discount
```

**توضیح فارسی:**
این تابع باید:
- **نقطه تعادل قیمت** را محاسبه کند: (بالاترین قیمت 52 هفته + پایین‌ترین قیمت 52 هفته) / 2
- **ناحیه پایین‌تر از این نقطه** = Discount Zone (قیمت ارزان و کم‌فروخته)
- در این ناحیه، **انتظار: قیمت بالا برخواهد رفت**
- این **ناحیه را با مستطیل آبی روشن** نمایش دهید

---

### **PROMPT 6.3: Identify Equilibrium Zone**

```
Create a function in MQL5 that identifies Equilibrium Zone on XAUUSD.

Requirements:
1. Function name: IdentifyEquilibriumZone()
2. Equilibrium Zone Definition:
   - Calculate: EQ_Level = (Highest_52weeks + Lowest_52weeks) / 2
   - EQ_Zone = Small zone AROUND EQ_Level (±0.5% of price)
   - Equilibrium Zone represents the BALANCE between buyers and sellers
   - When price is in EQ zone: Neither bullish nor bearish bias

3. Zone Boundaries:
   - g_EQ_Mid = (Highest_52weeks + Lowest_52weeks) / 2
   - g_EQ_Top = g_EQ_Mid + (g_EQ_Mid * 0.005) (0.5% above)
   - g_EQ_Bottom = g_EQ_Mid - (g_EQ_Mid * 0.005) (0.5% below)

4. Display on chart:
   - Draw GRAY RECTANGLE from g_EQ_Bottom to g_EQ_Top
   - Fill color: GRAY (opacity: 30%)
   - Border color: GRAY (solid line style)
   - Add label: "EQ" at the center, text color: GRAY
   - This zone acts as a "consolidation" or "range" indicator

5. Zone Significance:
   - When price in Equilibrium: Wait for breakout before trading
   - When price breaks above EQ: Move to Premium Zone (potential sell)
   - When price breaks below EQ: Move to Discount Zone (potential buy)

6. Store results:
   - g_EQ_Mid (double)
   - g_EQ_Top (double)
   - g_EQ_Bottom (double)
   - g_InEquilibriumZone (bool) - true if current price in EQ
```

**توضیح فارسی:**
این تابع باید:
- **نقطه تعادل دقیق** را محاسبه کند
- یک **ناحیه کوچک در اطراف این نقطه** تعریف کند
- این ناحیه نشان می‌دهد: **خریداران و فروشندگان مساوی هستند**
- این **ناحیه را با مستطیل خاکستری** نمایش دهید

---

# 📌 STEP 7: CONFLUENCE SIGNALS
## تایید سیگنال‌ها با چندین شرط

### **PROMPT 7.1: Generate LONG (Bullish) Trading Signal**

```
Create a function in MQL5 that generates LONG (Bullish) trading signals on XAUUSD.

Requirements:
1. Function name: GenerateLongSignal()
2. LONG Signal Conditions (ALL must be TRUE):
   
   Condition 1: Structure
   - g_BullishBOS = true OR g_BullishCHoCH = true
   - (Price has broken above previous swing high)
   
   Condition 2: Order Block
   - g_BullishOB_Active = true
   - Current Price is APPROACHING the Bullish Order Block
   - Entry condition: Close > g_BullishOB_Bottom (OB is broken)
   
   Condition 3: Zone Confirmation
   - g_InDiscountZone = true
   - (Price is in CHEAP territory - good buying opportunity)
   
   Condition 4: FVG (Optional but recommended)
   - g_BullishFVG_Detected = true
   - Current price is near the bottom of FVG
   - FVG_Strength = STRONG (not weak)
   
   Condition 5: EQH/EQL
   - g_EQL_Detected = true
   - (Price has bounced from equal lows - support confirmed)

3. Signal Strength Calculation:
   - Count how many conditions are MET: 1-5
   - Signal Strength = (Conditions Met / 5) * 100
   - IF Strength >= 80%: HIGH confidence LONG
   - IF Strength >= 60%: MEDIUM confidence LONG
   - IF Strength < 60%: LOW confidence (skip)

4. Alert & Display:
   - Alert: "LONG SIGNAL GENERATED! Confidence: " + DoubleToString(Signal_Strength, 1) + "%"
   - Draw BLUE CIRCLE at current bar
   - Draw BLUE ARROW pointing UP
   - Play "bell" sound

5. Store results:
   - g_LongSignal_Generated (bool)
   - g_LongSignal_Confidence (double)
   - g_LongSignal_Bar (int)
   - g_LongSignal_Price (double)
```

**توضیح فارسی:**
این تابع باید **سیگنال خریدی** را تولید کند وقتی:
- ✅ **BOS صعودی** یا **CHoCH صعودی** تشخیص داده شود
- ✅ **Order Block خریداری** (نهادها قبلاً خریدند) شناسایی شود
- ✅ **قیمت در Discount Zone** باشد (ارزان است)
- ✅ **FVG صعودی** تایید کند (اختیاری)
- ✅ **Equal Lows** نشان دهد قیمت از حمایت برگردد

هر چه **شرایط بیشتری برقرار باشند** → **اعتماد بیشتر**

---

### **PROMPT 7.2: Generate SHORT (Bearish) Trading Signal**

```
Create a function in MQL5 that generates SHORT (Bearish) trading signals on XAUUSD.

Requirements:
1. Function name: GenerateShortSignal()
2. SHORT Signal Conditions (ALL must be TRUE):
   
   Condition 1: Structure
   - g_BearishBOS = true OR g_BearishCHoCH = true
   - (Price has broken below previous swing low)
   
   Condition 2: Order Block
   - g_BearishOB_Active = true
   - Current Price is APPROACHING the Bearish Order Block
   - Entry condition: Close < g_BearishOB_Top (OB is broken)
   
   Condition 3: Zone Confirmation
   - g_InPremiumZone = true
   - (Price is in EXPENSIVE territory - good selling opportunity)
   
   Condition 4: FVG (Optional but recommended)
   - g_BearishFVG_Detected = true
   - Current price is near the top of FVG
   - FVG_Strength = STRONG (not weak)
   
   Condition 5: EQH/EQL
   - g_EQH_Detected = true
   - (Price has been rejected from equal highs - resistance confirmed)

3. Signal Strength Calculation:
   - Count how many conditions are MET: 1-5
   - Signal Strength = (Conditions Met / 5) * 100
   - IF Strength >= 80%: HIGH confidence SHORT
   - IF Strength >= 60%: MEDIUM confidence SHORT
   - IF Strength < 60%: LOW confidence (skip)

4. Alert & Display:
   - Alert: "SHORT SIGNAL GENERATED! Confidence: " + DoubleToString(Signal_Strength, 1) + "%"
   - Draw RED CIRCLE at current bar
   - Draw RED ARROW pointing DOWN
   - Play "bell" sound

5. Store results:
   - g_ShortSignal_Generated (bool)
   - g_ShortSignal_Confidence (double)
   - g_ShortSignal_Bar (int)
   - g_ShortSignal_Price (double)
```

**توضیح فارسی:**
این تابع باید **سیگنال فروشی** را تولید کند وقتی:
- ✅ **BOS نزولی** یا **CHoCH نزولی** تشخیص داده شود
- ✅ **Order Block فروختی** (نهادها قبلاً فروختند) شناسایی شود
- ✅ **قیمت در Premium Zone** باشد (گران است)
- ✅ **FVG نزولی** تایید کند (اختیاری)
- ✅ **Equal Highs** نشان دهد قیمت از مقاومت برگردد

هر چه **شرایط بیشتری برقرار باشند** → **اعتماد بیشتر**

---

# 📌 STEP 8: RISK MANAGEMENT - STOP LOSS
## مدیریت ریسک - تعیین محل توقف ضرر

### **PROMPT 8.1: Calculate Stop Loss for LONG Entry**

```
Create a function in MQL5 that calculates Stop Loss for LONG entries on XAUUSD.

Requirements:
1. Function name: CalculateLongStopLoss()
2. Parameters:
   - double entry_price (the price where we enter LONG)
   
3. SL Option 1: Below Swing Low (Recommended)
   - SL_Price = g_SwingLow - (g_SwingLow * 0.001)
   - (Place SL 0.1% below the last swing low)
   - Safety margin to avoid false stops

4. SL Option 2: Below Order Block
   - IF g_BullishOB_Bottom is known:
   - SL_Price = g_BullishOB_Bottom - (g_BullishOB_Bottom * 0.001)
   - (Place SL below the Order Block level)

5. SL Option 3: Below Support Level (Alternative)
   - Calculate nearest support: 
   - Support = Lowest(Low, 20) [lowest of last 20 bars]
   - SL_Price = Support - (Support * 0.001)

6. Choose the HIGHEST of the three options:
   - g_LongSL_Price = MAX(SL_Option1, SL_Option2, SL_Option3)
   - This ensures SL is as tight as possible without being immediately hit

7. Calculate SL in PIPS:
   - Point = SymbolInfoDouble(Symbol(), SYMBOL_POINT) [0.01 for gold]
   - g_LongSL_Pips = ABS(entry_price - g_LongSL_Price) / Point
   - Example: if entry = 2050.00 and SL = 2045.00 → SL = 500 pips

8. Display on chart:
   - Draw RED HORIZONTAL DASHED LINE at g_LongSL_Price
   - Draw arrow from entry to SL showing distance
   - Add label: "SL: " + DoubleToString(g_LongSL_Price, 2) + " (" + IntegerToString(g_LongSL_Pips) + " pips)"
   - Use text color: RED

9. Store results:
   - g_LongSL_Price (double)
   - g_LongSL_Pips (double)
   - g_LongEntry_Price (double)
```

**توضیح فارسی:**
محل توقف ضرر برای خریدی باید:
- **پایین‌تر از Swing Low** (آخرین نقطه ضعیف)
- **یا پایین‌تر از Bullish Order Block**
- **یا پایین‌تر از Support**
- **از این سه: بالاترین را انتخاب کنید** (بسیار محکم نباشد)
- این فاصله را به **پیپ** تبدیل کنید

---

### **PROMPT 8.2: Calculate Stop Loss for SHORT Entry**

```
Create a function in MQL5 that calculates Stop Loss for SHORT entries on XAUUSD.

Requirements:
1. Function name: CalculateShortStopLoss()
2. Parameters:
   - double entry_price (the price where we enter SHORT)
   
3. SL Option 1: Above Swing High (Recommended)
   - SL_Price = g_SwingHigh + (g_SwingHigh * 0.001)
   - (Place SL 0.1% above the last swing high)
   - Safety margin to avoid false stops

4. SL Option 2: Above Order Block
   - IF g_BearishOB_Top is known:
   - SL_Price = g_BearishOB_Top + (g_BearishOB_Top * 0.001)
   - (Place SL above the Order Block level)

5. SL Option 3: Above Resistance Level (Alternative)
   - Calculate nearest resistance: 
   - Resistance = Highest(High, 20) [highest of last 20 bars]
   - SL_Price = Resistance + (Resistance * 0.001)

6. Choose the LOWEST of the three options:
   - g_ShortSL_Price = MIN(SL_Option1, SL_Option2, SL_Option3)
   - This ensures SL is as tight as possible without being immediately hit

7. Calculate SL in PIPS:
   - Point = SymbolInfoDouble(Symbol(), SYMBOL_POINT) [0.01 for gold]
   - g_ShortSL_Pips = ABS(entry_price - g_ShortSL_Price) / Point
   - Example: if entry = 2050.00 and SL = 2055.00 → SL = 500 pips

8. Display on chart:
   - Draw RED HORIZONTAL DASHED LINE at g_ShortSL_Price
   - Draw arrow from entry to SL showing distance
   - Add label: "SL: " + DoubleToString(g_ShortSL_Price, 2) + " (" + IntegerToString(g_ShortSL_Pips) + " pips)"
   - Use text color: RED

9. Store results:
   - g_ShortSL_Price (double)
   - g_ShortSL_Pips (double)
   - g_ShortEntry_Price (double)
```

**توضیح فارسی:**
محل توقف ضرر برای فروشی باید:
- **بالاتر از Swing High** (آخرین نقطه قوی)
- **یا بالاتر از Bearish Order Block**
- **یا بالاتر از Resistance**
- **از این سه: پایین‌ترین را انتخاب کنید** (بسیار محکم نباشد)
- این فاصله را به **پیپ** تبدیل کنید

---

# 📌 STEP 9: RISK MANAGEMENT - TAKE PROFIT
## مدیریت ریسک - تعیین محل سود

### **PROMPT 9.1: Calculate Take Profit for LONG Entry**

```
Create a function in MQL5 that calculates Take Profit for LONG entries on XAUUSD.

Requirements:
1. Function name: CalculateLongTakeProfit()
2. Parameters:
   - double entry_price (the price where we enter LONG)
   - double sl_pips (stop loss in pips calculated from PROMPT 8.1)

3. TP Option 1: Next Swing High
   - TP_Price = g_SwingHigh (or next expected swing high)
   - Target the nearest resistance above entry

4. TP Option 2: At Premium Zone Top
   - IF g_InDiscountZone = true:
   - TP_Price = g_PremiumZone_Bottom (move towards premium zone)
   - Or TP_Price = g_PremiumZone_Top (maximum profit target)

5. TP Option 3: Risk-Reward Ratio Based
   - Minimum ratio: 1:2 (if SL = 500 pips, TP should be 1000 pips away)
   - Calculate: TP_Price = entry_price + (sl_pips * 2) * Point
   - Point = SymbolInfoDouble(Symbol(), SYMBOL_POINT) [0.01 for gold]

6. TP Option 4: At Equal High Level
   - IF g_EQH_Detected = true:
   - TP_Price = g_EQH_Price (target equal highs as resistance)

7. Choose the BEST TP using this priority:
   1. IF g_EQH_Detected = true: Use TP_Option4
   2. ELSE IF g_InDiscountZone = true: Use TP_Option2
   3. ELSE: Use TP_Option3 (risk-reward ratio)

8. Calculate TP in PIPS:
   - g_LongTP_Pips = ABS(TP_Price - entry_price) / Point
   - Calculate Risk-Reward Ratio: RR_Ratio = g_LongTP_Pips / g_LongSL_Pips
   - IF RR_Ratio < 1.5: Reject this trade (too risky)
   - IF RR_Ratio >= 2.0: HIGH confidence trade

9. Display on chart:
   - Draw GREEN HORIZONTAL SOLID LINE at g_LongTP_Price
   - Draw arrow from entry to TP showing direction (upward)
   - Add label: "TP: " + DoubleToString(g_LongTP_Price, 2) + " (" + IntegerToString(g_LongTP_Pips) + " pips)"
   - Display RR Ratio: "1:" + DoubleToString(RR_Ratio, 1) next to TP line
   - Use text color: GREEN

10. Store results:
    - g_LongTP_Price (double)
    - g_LongTP_Pips (double)
    - g_LongRR_Ratio (double)
```

**توضیح فارسی:**
محل سود برای خریدی باید:
- **در Swing High بعدی** (مقاومت بعدی)
- **یا در Premium Zone** (قیمت گران)
- **یا با نسبت ریسک به سود 1:2** (اگر ریسک 500 پیپ → سود 1000 پیپ)
- **یا در Equal High** (قله‌های مساوی)

**اهم: نسبت ریسک/سود باید حداقل 1.5:1 باشد، بهتر 2:1 یا بیشتر**

---

### **PROMPT 9.2: Calculate Take Profit for SHORT Entry**

```
Create a function in MQL5 that calculates Take Profit for SHORT entries on XAUUSD.

Requirements:
1. Function name: CalculateShortTakeProfit()
2. Parameters:
   - double entry_price (the price where we enter SHORT)
   - double sl_pips (stop loss in pips calculated from PROMPT 8.2)

3. TP Option 1: Next Swing Low
   - TP_Price = g_SwingLow (or next expected swing low)
   - Target the nearest support below entry

4. TP Option 2: At Discount Zone Bottom
   - IF g_InPremiumZone = true:
   - TP_Price = g_DiscountZone_Top (move towards discount zone)
   - Or TP_Price = g_DiscountZone_Bottom (maximum profit target)

5. TP Option 3: Risk-Reward Ratio Based
   - Minimum ratio: 1:2 (if SL = 500 pips, TP should be 1000 pips away)
   - Calculate: TP_Price = entry_price - (sl_pips * 2) * Point
   - Point = SymbolInfoDouble(Symbol(), SYMBOL_POINT) [0.01 for gold]

6. TP Option 4: At Equal Low Level
   - IF g_EQL_Detected = true:
   - TP_Price = g_EQL_Price (target equal lows as support)

7. Choose the BEST TP using this priority:
   1. IF g_EQL_Detected = true: Use TP_Option4
   2. ELSE IF g_InPremiumZone = true: Use TP_Option2
   3. ELSE: Use TP_Option3 (risk-reward ratio)

8. Calculate TP in PIPS:
   - g_ShortTP_Pips = ABS(entry_price - TP_Price) / Point
   - Calculate Risk-Reward Ratio: RR_Ratio = g_ShortTP_Pips / g_ShortSL_Pips
   - IF RR_Ratio < 1.5: Reject this trade (too risky)
   - IF RR_Ratio >= 2.0: HIGH confidence trade

9. Display on chart:
   - Draw GREEN HORIZONTAL SOLID LINE at g_ShortTP_Price
   - Draw arrow from entry to TP showing direction (downward)
   - Add label: "TP: " + DoubleToString(g_ShortTP_Price, 2) + " (" + IntegerToString(g_ShortTP_Pips) + " pips)"
   - Display RR Ratio: "1:" + DoubleToString(RR_Ratio, 1) next to TP line
   - Use text color: GREEN

10. Store results:
    - g_ShortTP_Price (double)
    - g_ShortTP_Pips (double)
    - g_ShortRR_Ratio (double)
```

**توضیح فارسی:**
محل سود برای فروشی باید:
- **در Swing Low بعدی** (حمایت بعدی)
- **یا در Discount Zone** (قیمت ارزان)
- **یا با نسبت ریسک به سود 1:2** (اگر ریسک 500 پیپ → سود 1000 پیپ)
- **یا در Equal Low** (دره‌های مساوی)

**اهم: نسبت ریسک/سود باید حداقل 1.5:1 باشد، بهتر 2:1 یا بیشتر**

---

# 📌 STEP 10: POSITION SIZING & LOT CALCULATION
## محاسبه اندازه پوزیشن

### **PROMPT 10.1: Calculate Lot Size Based on Risk**

```
Create a function in MQL5 that calculates appropriate lot size for XAUUSD based on risk management.

Requirements:
1. Function name: CalculateLotSize()
2. Parameters:
   - double account_balance (current account equity)
   - double risk_percent (risk per trade in % - recommended: 1-2%)
   - double sl_pips (stop loss in pips)

3. Risk Calculation:
   - Risk_Amount = account_balance * (risk_percent / 100)
   - Example: Balance = $10,000, Risk% = 2% → Risk_Amount = $200

4. Lot Calculation for GOLD (XAUUSD):
   - For 1 lot: 100 troy ounces = $100 profit per 1 pip move
   - Calculate: Lot_Size = Risk_Amount / (sl_pips * 100)
   - Example: Risk = $200, SL = 500 pips → Lot_Size = 200 / (500 * 100) = 0.004 lots

5. Lot Size Constraints:
   - Minimum Lot = 0.01 (smallest standard lot)
   - Maximum Lot = 10 (safety limit)
   - IF Lot_Size < 0.01: Set Lot_Size = 0.01 (minimum)
   - IF Lot_Size > 10: Set Lot_Size = 10 (maximum)

6. Verification:
   - Recalculate actual risk in $ based on final lot size:
   - Actual_Risk = Lot_Size * sl_pips * 100
   - IF Actual_Risk > Risk_Amount * 1.1: Adjust lot down
   - Verify calculation in strategy tester

7. Display & Store:
   - Alert: "Calculated Lot Size: " + DoubleToString(Lot_Size, 3)
   - Alert: "Risk per trade: $" + DoubleToString(Risk_Amount, 2)
   - Alert: "Potential Loss: $" + DoubleToString(Actual_Risk, 2)
   - g_CalculatedLot = Lot_Size (double)
   - g_RiskAmount = Risk_Amount (double)
```

**توضیح فارسی:**
محاسبه سایز لات:
1. **تعیین ریسک**: 2% از حساب = $200
2. **محاسبه لات**: Risk ÷ (SL × 100)
3. مثال: $200 ÷ (500 × 100) = 0.004 لات
4. **حدود**: از 0.01 تا 10 لات
5. اگر محاسبه شده < 0.01 → استفاده از 0.01
6. اگر محاسبه شده > 10 → استفاده از 10

---

### **PROMPT 10.2: Validate Position Size**

```
Create a function in MQL5 that validates calculated lot size is appropriate.

Requirements:
1. Function name: ValidateLotSize()
2. Parameters:
   - double calculated_lot (from CalculateLotSize())
   - double account_balance
   - double max_drawdown_percent (maximum % of account risked - default: 2%)

3. Validation Checks:
   
   Check 1: Account Limit
   - Margin_Required = calculated_lot * 100 * current_price / 100
   - Available_Margin = AccountFreeMargin()
   - IF Margin_Required > Available_Margin * 0.5:
     - Reduce lot to 50% of available margin
     - Alert: "Warning: Lot size reduced due to insufficient margin"
   
   Check 2: Drawdown Limit
   - Max_Loss = account_balance * (max_drawdown_percent / 100)
   - Actual_Loss_At_SL = calculated_lot * sl_pips * 100
   - IF Actual_Loss_At_SL > Max_Loss:
     - Reduce lot proportionally
     - Alert: "Warning: Lot size reduced to stay within drawdown limit"
   
   Check 3: Consecutive Loss Protection
   - IF g_ConsecutiveLosses >= 2:
     - Reduce lot to 50% of normal size
     - Alert: "Risk reduced: " + IntegerToString(g_ConsecutiveLosses) + " consecutive losses"
   
   Check 4: Account Growth Mode
   - IF g_Win_Percent >= 70%:
     - Can use full calculated lot
   - ELSE IF g_Win_Percent >= 50%:
     - Reduce lot to 75% of calculated
   - ELSE:
     - Reduce lot to 50% of calculated (conservative mode)

4. Final Decision:
   - g_ValidatedLot = final approved lot size
   - g_LotApproved = true/false (proceed with trade or skip)
   - IF g_ValidatedLot >= 0.01: g_LotApproved = true
   - ELSE: g_LotApproved = false (too risky, skip trade)

5. Display Result:
   - Alert: "Final Lot Size: " + DoubleToString(g_ValidatedLot, 3) + " lots"
   - Alert: "Trade Approved: " + (g_LotApproved ? "YES" : "NO")
```

**توضیح فارسی:**
تایید سایز لات:
- ✅ کافی margin در حساب دارد؟
- ✅ ریسک از محدودیت drawdown تجاوز نکند؟
- ✅ اگر متوالی 2 معامله باختیم → لات کم کنید
- ✅ اگر win rate بالا → از لات بیشتر استفاده کنید
- ✅ اگر شرایط خوب نیست → از معامله بپرهیزید

---

# 📌 STEP 11: TRADE ENTRY
## ورود به معامله

### **PROMPT 11.1: Place LONG Entry Order**

```
Create a function in MQL5 that places a LONG (Buy) entry order on XAUUSD.

Requirements:
1. Function name: PlaceLongEntry()
2. Prerequisites:
   - g_LongSignal_Generated = true
   - g_LongSignal_Confidence >= 60%
   - g_ValidatedLot >= 0.01
   - g_LotApproved = true
   - Current price is not more than 50 pips from entry_price

3. Order Type Options:
   
   Option A: Buy Market (immediate entry)
   - Use if BOS has just occurred and momentum is strong
   - Entry_Price = Ask price (current market price)
   - Recommendation: Use if g_BullishBOS = true or g_BullishCHoCH = true
   
   Option B: Buy Limit (wait for specific price)
   - Use if order block needs to be tested first
   - Entry_Price = g_BullishOB_Bottom (bottom of order block)
   - Recommendation: Use if g_BullishOB_Active = true
   - Set timeout: 20 bars (if not filled within 20 bars, cancel)

4. Order Placement Code:
   ```
   MqlTradeRequest request={};
   MqlTradeResult result={};
   
   request.action = ORDER_TYPE_BUY;
   request.symbol = "XAUUSD";
   request.volume = g_ValidatedLot;
   request.price = g_LongEntry_Price;
   request.sl = g_LongSL_Price;
   request.tp = g_LongTP_Price;
   request.deviation = 10;
   request.magic = 123456; // unique identifier
   request.comment = "LONG Entry - SMC Strategy";
   request.type_filling = ORDER_FILLING_FOK; // Fill or Kill
   
   if(!OrderSend(request, result)) {
       Alert("Buy order failed! Error: ", GetLastError());
       return false;
   }
   ```

5. Trade Tracking:
   - g_OpenTrade_Type = 1 (long)
   - g_OpenTrade_Ticket = result.order
   - g_OpenTrade_Entry = g_LongEntry_Price
   - g_OpenTrade_SL = g_LongSL_Price
   - g_OpenTrade_TP = g_LongTP_Price
   - g_OpenTrade_Lots = g_ValidatedLot
   - g_OpenTrade_Bar = current bar index

6. Display on Chart:
   - Draw BLUE CIRCLE at entry price
   - Draw BLUE LINE from entry to current price (vertical)
   - Add label: "BUY @ " + DoubleToString(g_LongEntry_Price, 2)
   - Display: "SL: " + DoubleToString(g_LongSL_Price, 2)
   - Display: "TP: " + DoubleToString(g_LongTP_Price, 2)

7. Alert & Notification:
   - Alert("LONG ORDER PLACED!")
   - Alert("Entry: " + DoubleToString(g_LongEntry_Price, 2))
   - Alert("SL: " + DoubleToString(g_LongSL_Price, 2) + " (" + IntegerToString(g_LongSL_Pips) + " pips)")
   - Alert("TP: " + DoubleToString(g_LongTP_Price, 2) + " (" + IntegerToString(g_LongTP_Pips) + " pips)")
   - Alert("Lots: " + DoubleToString(g_ValidatedLot, 3))
   - Play "success" sound
```

**توضیح فارسی:**
ورود LONG معامله:
1. **شرایط**: سیگنال تایید شده، اندازه لات مناسب
2. **نوع سفارش**: 
   - Buy Market (فوری) = اگر BOS تازه رخ داده
   - Buy Limit (منتظر) = اگر Order Block باید تست شود
3. **ترک SL و TP** با سفارش
4. **ثبت معلومات** معامله برای ردیابی
5. **نمایش** روی چارت و هشدار صوتی

---

### **PROMPT 11.2: Place SHORT Entry Order**

```
Create a function in MQL5 that places a SHORT (Sell) entry order on XAUUSD.

Requirements:
1. Function name: PlaceShortEntry()
2. Prerequisites:
   - g_ShortSignal_Generated = true
   - g_ShortSignal_Confidence >= 60%
   - g_ValidatedLot >= 0.01
   - g_LotApproved = true
   - Current price is not more than 50 pips from entry_price

3. Order Type Options:
   
   Option A: Sell Market (immediate entry)
   - Use if BOS has just occurred and momentum is strong
   - Entry_Price = Bid price (current market price)
   - Recommendation: Use if g_BearishBOS = true or g_BearishCHoCH = true
   
   Option B: Sell Limit (wait for specific price)
   - Use if order block needs to be tested first
   - Entry_Price = g_BearishOB_Top (top of order block)
   - Recommendation: Use if g_BearishOB_Active = true
   - Set timeout: 20 bars (if not filled within 20 bars, cancel)

4. Order Placement Code:
   ```
   MqlTradeRequest request={};
   MqlTradeResult result={};
   
   request.action = ORDER_TYPE_SELL;
   request.symbol = "XAUUSD";
   request.volume = g_ValidatedLot;
   request.price = g_ShortEntry_Price;
   request.sl = g_ShortSL_Price;
   request.tp = g_ShortTP_Price;
   request.deviation = 10;
   request.magic = 123456; // unique identifier
   request.comment = "SHORT Entry - SMC Strategy";
   request.type_filling = ORDER_FILLING_FOK; // Fill or Kill
   
   if(!OrderSend(request, result)) {
       Alert("Sell order failed! Error: ", GetLastError());
       return false;
   }
   ```

5. Trade Tracking:
   - g_OpenTrade_Type = -1 (short)
   - g_OpenTrade_Ticket = result.order
   - g_OpenTrade_Entry = g_ShortEntry_Price
   - g_OpenTrade_SL = g_ShortSL_Price
   - g_OpenTrade_TP = g_ShortTP_Price
   - g_OpenTrade_Lots = g_ValidatedLot
   - g_OpenTrade_Bar = current bar index

6. Display on Chart:
   - Draw RED CIRCLE at entry price
   - Draw RED LINE from entry to current price (vertical)
   - Add label: "SELL @ " + DoubleToString(g_ShortEntry_Price, 2)
   - Display: "SL: " + DoubleToString(g_ShortSL_Price, 2)
   - Display: "TP: " + DoubleToString(g_ShortTP_Price, 2)

7. Alert & Notification:
   - Alert("SHORT ORDER PLACED!")
   - Alert("Entry: " + DoubleToString(g_ShortEntry_Price, 2))
   - Alert("SL: " + DoubleToString(g_ShortSL_Price, 2) + " (" + IntegerToString(g_ShortSL_Pips) + " pips)")
   - Alert("TP: " + DoubleToString(g_ShortTP_Price, 2) + " (" + IntegerToString(g_ShortTP_Pips) + " pips)")
   - Alert("Lots: " + DoubleToString(g_ValidatedLot, 3))
   - Play "success" sound
```

**توضیح فارسی:**
ورود SHORT معامله:
1. **شرایط**: سیگنال تایید شده، اندازه لات مناسب
2. **نوع سفارش**: 
   - Sell Market (فوری) = اگر BOS تازه رخ داده
   - Sell Limit (منتظر) = اگر Order Block باید تست شود
3. **ترک SL و TP** با سفارش
4. **ثبت معلومات** معامله برای ردیابی
5. **نمایش** روی چارت و هشدار صوتی

---

# 📌 STEP 12: TRADE MANAGEMENT & EXIT
## مدیریت معامله و خروج

### **PROMPT 12.1: Monitor Open Trade**

```
Create a function in MQL5 that monitors an open LONG trade on XAUUSD.

Requirements:
1. Function name: MonitorLongTrade()
2. Prerequisites:
   - g_OpenTrade_Type = 1 (long trade is open)
   - g_OpenTrade_Ticket > 0 (valid order)

3. Trade Monitoring Variables:
   - g_TradeProfit = current profit/loss in $
   - g_TradeProfit_Pips = current profit/loss in pips
   - g_TradeProfit_Percent = profit as % of account balance
   - g_TradeRiskReward_Current = current price risk/reward ratio

4. Update Variables Each Bar:
   ```
   g_TradeProfit = (Close - g_OpenTrade_Entry) * g_OpenTrade_Lots * 100
   g_TradeProfit_Pips = (Close - g_OpenTrade_Entry) / Point
   g_TradeProfit_Percent = (g_TradeProfit / g_AccountBalance) * 100
   g_TradeRiskReward_Current = g_TradeProfit_Pips / g_LongSL_Pips
   ```

5. Display Real-Time Trade Status:
   - Draw BLUE LINE from entry to current price
   - If Profit: use GREEN color
   - If Loss: use RED color
   - Update label dynamically:
     - "LONG Trade"
     - "Entry: " + DoubleToString(g_OpenTrade_Entry, 2)
     - "Current: " + DoubleToString(Close, 2)
     - "P&L: $" + DoubleToString(g_TradeProfit, 2)
     - "P&L: " + DoubleToString(g_TradeProfit_Pips, 1) + " pips"
     - "Bars: " + IntegerToString(current_bar - g_OpenTrade_Bar)

6. Trailing Stop Loss (Optional Enhancement):
   - IF Close > g_OpenTrade_Entry + (g_LongTP_Pips * Point * 0.5):
     - Move SL up to break-even + 10 pips
     - Alert: "Trailing Stop activated! SL moved to: " + DoubleToString(new_SL, 2)
     - Lock in some profit

7. Early Exit Conditions (Confluence Signals):
   - IF Bearish BOS is detected: Consider taking 50% profit
   - IF bearish FVG appears above entry: Close position and wait
   - Alert: "Warning: Trend reversal signal detected"

8. Time-Based Exit (If not filled):
   - IF current_bar - g_OpenTrade_Bar > 100:
     - Close 50% of position (take profits)
     - Alert: "100 bars passed, taking partial profit"

9. Store Trade Details for Analysis:
   - g_TradeHighPrice = highest price reached (for analysis)
   - g_TradeLowPrice = lowest price reached (for analysis)
```

**توضیح فارسی:**
نظارت بر معامله LONG:
- **بروز رسانی P&L** (سود/زیان) هر شمع
- **تغییر رنگ** خط بر اساس سود (سبز) یا زیان (قرمز)
- **نمایش معلومات** در برچسب روی چارت
- **Trailing Stop** = حرکت SL به سمت بالا برای ایمن‌سازی سود
- **خروج زودهنگام** اگر سیگنال معکوس تشخیص داده شود
- **خروج بر اساس زمان** = بعد از 100 شمع، 50% پوزیشن ببندید

---

### **PROMPT 12.2: Close Trade at Take Profit**

```
Create a function in MQL5 that closes a trade when Take Profit is reached on XAUUSD.

Requirements:
1. Function name: CloseTrade_AtTP()
2. Prerequisites:
   - g_OpenTrade_Type != 0 (trade is open)
   - g_OpenTrade_TP is set (take profit level exists)

3. TP Trigger Conditions:

   For LONG Trades:
   - IF Close >= g_LongTP_Price:
     - Trade has reached or exceeded take profit level
     - Proceed to close position

   For SHORT Trades:
   - IF Close <= g_ShortTP_Price:
     - Trade has reached or exceeded take profit level
     - Proceed to close position

4. Close Order Code:
   ```
   MqlTradeRequest close_request={};
   MqlTradeResult close_result={};
   
   close_request.action = TRADE_ACTION_DEAL;
   close_request.position = g_OpenTrade_Ticket;
   
   if(g_OpenTrade_Type == 1) {  // LONG - Sell to close
       close_request.type = ORDER_TYPE_SELL;
       close_request.price = Bid;
   }
   else if(g_OpenTrade_Type == -1) {  // SHORT - Buy to close
       close_request.type = ORDER_TYPE_BUY;
       close_request.price = Ask;
   }
   
   close_request.volume = g_OpenTrade_Lots;
   close_request.symbol = "XAUUSD";
   close_request.deviation = 10;
   close_request.magic = 123456;
   close_request.comment = "Take Profit Hit";
   
   if(!OrderSend(close_request, close_result)) {
       Alert("Close order failed! Error: ", GetLastError());
       return false;
   }
   ```

5. Calculate Final Results:
   - Exit_Price = current Close price (or TP price)
   - g_TradeProfit_Final = (Exit_Price - g_OpenTrade_Entry) * g_OpenTrade_Lots * 100
   - g_TradeProfit_Pips_Final = (Exit_Price - g_OpenTrade_Entry) / Point
   - g_TradeReturn_Percent = (g_TradeProfit_Final / g_AccountBalance) * 100

6. Update Statistics:
   - g_TotalWinTrades += 1
   - g_TotalProfit += g_TradeProfit_Final
   - g_ConsecutiveWins += 1
   - g_ConsecutiveLosses = 0 (reset)
   - g_Win_Percent = (g_TotalWinTrades / g_TotalTrades) * 100

7. Display Result:
   - Draw GREEN CHECK MARK (✓) at close price
   - Add label: "TP HIT!"
   - Alert: "TAKE PROFIT HIT!"
   - Alert: "Exit: " + DoubleToString(Exit_Price, 2)
   - Alert: "Profit: $" + DoubleToString(g_TradeProfit_Final, 2)
   - Alert: "Pips: " + IntegerToString(g_TradeProfit_Pips_Final)
   - Alert: "Return: " + DoubleToString(g_TradeReturn_Percent, 2) + "%"
   - Play "victory" sound (3 beeps)

8. Reset Trade Variables:
   - g_OpenTrade_Type = 0 (no open trade)
   - g_OpenTrade_Ticket = -1
   - Ready for next signal
```

**توضیح فارسی:**
بستن معامله در TP:
- وقتی **قیمت به Take Profit رسید**
- **بفروش معامله برای LONG** (فروخت تا سود بگیری)
- **خرید معامله برای SHORT** (خرید تا سود بگیری)
- **ثبت سود** و بروز رسانی آمار
- **نمایش نتیجه** روی چارت

---

### **PROMPT 12.3: Close Trade at Stop Loss**

```
Create a function in MQL5 that closes a trade when Stop Loss is reached on XAUUSD.

Requirements:
1. Function name: CloseTrade_AtSL()
2. Prerequisites:
   - g_OpenTrade_Type != 0 (trade is open)
   - g_OpenTrade_SL is set (stop loss level exists)

3. SL Trigger Conditions:

   For LONG Trades:
   - IF Close <= g_LongSL_Price:
     - Trade has reached or gone below stop loss level
     - Close position immediately

   For SHORT Trades:
   - IF Close >= g_ShortSL_Price:
     - Trade has reached or gone above stop loss level
     - Close position immediately

4. Close Order Code:
   ```
   MqlTradeRequest close_request={};
   MqlTradeResult close_result={};
   
   close_request.action = TRADE_ACTION_DEAL;
   close_request.position = g_OpenTrade_Ticket;
   
   if(g_OpenTrade_Type == 1) {  // LONG - Sell to close
       close_request.type = ORDER_TYPE_SELL;
       close_request.price = Bid;
   }
   else if(g_OpenTrade_Type == -1) {  // SHORT - Buy to close
       close_request.type = ORDER_TYPE_BUY;
       close_request.price = Ask;
   }
   
   close_request.volume = g_OpenTrade_Lots;
   close_request.symbol = "XAUUSD";
   close_request.deviation = 10;
   close_request.magic = 123456;
   close_request.comment = "Stop Loss Hit";
   
   if(!OrderSend(close_request, close_result)) {
       Alert("Close order failed! Error: ", GetLastError());
       return false;
   }
   ```

5. Calculate Final Results:
   - Exit_Price = current Close price (or SL price)
   - g_TradeLoss_Final = (g_OpenTrade_Entry - Exit_Price) * g_OpenTrade_Lots * 100
   - g_TradeLoss_Pips_Final = (g_OpenTrade_Entry - Exit_Price) / Point
   - g_LossPercent = (g_TradeLoss_Final / g_AccountBalance) * 100

6. Update Statistics:
   - g_TotalLossTrades += 1
   - g_TotalLoss += g_TradeLoss_Final
   - g_ConsecutiveLosses += 1
   - g_ConsecutiveWins = 0 (reset)
   - g_Win_Percent = (g_TotalWinTrades / g_TotalTrades) * 100
   - g_Account_Drawdown = (g_MaxBalance - current_balance) / g_MaxBalance * 100

7. Display Result:
   - Draw RED X MARK (✗) at close price
   - Add label: "SL HIT!"
   - Alert: "STOP LOSS HIT!"
   - Alert: "Exit: " + DoubleToString(Exit_Price, 2)
   - Alert: "Loss: -$" + DoubleToString(g_TradeLoss_Final, 2)
   - Alert: "Pips: -" + IntegerToString(g_TradeLoss_Pips_Final)
   - Alert: "Loss: -" + DoubleToString(g_LossPercent, 2) + "%"
   - Play "loss" sound (buzzer)

8. Risk Management Response:
   - IF g_ConsecutiveLosses == 1:
     - Alert: "1 loss. Reduce lot size next trade."
   - IF g_ConsecutiveLosses == 2:
     - Alert: "2 consecutive losses! Skip next signal."
     - g_SkipNextSignal = true (wait 1 signal)
   - IF g_ConsecutiveLosses >= 3:
     - Alert: "3+ losses! Take a break. No trading today."
     - g_TradingPaused = true (pause until next day)

9. Reset Trade Variables:
   - g_OpenTrade_Type = 0 (no open trade)
   - g_OpenTrade_Ticket = -1
   - Ready for next signal (after pause rules)
```

**توضیح فارسی:**
بستن معامله در SL:
- وقتی **قیمت به Stop Loss رسید**
- **بفروش معامله برای LONG** (تلفات را محدود کن)
- **خرید معامله برای SHORT** (تلفات را محدود کن)
- **ثبت زیان** و بروز رسانی آمار
- **نمایش نتیجه** روی چارت
- **قوانین ایمنی**: بعد از 2 زیان متوالی، معامله بعدی را رد کنید

---

# 📌 STEP 13: PERFORMANCE TRACKING & STATISTICS
## ردیابی عملکرد و آمار

### **PROMPT 13.1: Track Trading Statistics**

```
Create a function in MQL5 that tracks comprehensive trading statistics on XAUUSD.

Requirements:
1. Function name: TrackTradingStats()
2. This function should update EVERY TRADE (after close)

3. Win/Loss Statistics:
   - g_TotalTrades = total number of closed trades
   - g_TotalWinTrades = total winning trades
   - g_TotalLossTrades = total losing trades
   - g_Win_Percent = (g_TotalWinTrades / g_TotalTrades) * 100
   - g_Loss_Percent = (g_TotalLossTrades / g_TotalTrades) * 100

4. Profit/Loss Statistics:
   - g_TotalProfit = sum of all winning trade profits
   - g_TotalLoss = sum of all losing trade losses
   - g_NetProfit = g_TotalProfit - g_TotalLoss
   - g_ProfitFactor = g_TotalProfit / g_TotalLoss (if TotalLoss > 0)
   - Expected ProfitFactor: >= 1.5 (good) or >= 2.0 (excellent)

5. Average Trade Statistics:
   - g_AvgWin = g_TotalProfit / g_TotalWinTrades (avg $ per winning trade)
   - g_AvgLoss = g_TotalLoss / g_TotalLossTrades (avg $ per losing trade)
   - g_Reward_RiskRatio = g_AvgWin / g_AvgLoss (should be > 1.5)

6. Consecutive Statistics:
   - g_ConsecutiveWins = current winning streak
   - g_ConsecutiveLosses = current losing streak
   - g_MaxConsecutiveWins = maximum winning streak achieved
   - g_MaxConsecutiveLosses = maximum losing streak achieved

7. Drawdown Statistics:
   - g_MaxBalance = highest account balance reached
   - g_MinBalance = lowest account balance during trading
   - g_Drawdown = (g_MaxBalance - current_balance) / g_MaxBalance * 100
   - g_MaxDrawdown = maximum drawdown percentage reached
   - Recovery_Time = bars needed to recover from max drawdown

8. Pips Statistics:
   - g_TotalPips_Win = total pips won from winning trades
   - g_TotalPips_Loss = total pips lost from losing trades
   - g_NetPips = g_TotalPips_Win - g_TotalPips_Loss
   - g_AvgPips_Per_Trade = g_NetPips / g_TotalTrades

9. Display Real-Time Statistics:
   - Create a dashboard with current statistics:
   ```
   "===== TRADING STATISTICS ====="
   "Total Trades: " + g_TotalTrades
   "Wins: " + g_TotalWinTrades + " (" + DoubleToString(g_Win_Percent, 1) + "%)"
   "Losses: " + g_TotalLossTrades + " (" + DoubleToString(g_Loss_Percent, 1) + "%)"
   ""
   "Net Profit: $" + DoubleToString(g_NetProfit, 2)
   "Total Pips: " + IntegerToString(g_NetPips)
   "Profit Factor: " + DoubleToString(g_ProfitFactor, 2)
   ""
   "Avg Win: $" + DoubleToString(g_AvgWin, 2)
   "Avg Loss: $" + DoubleToString(g_AvgLoss, 2)
   "Reward/Risk: " + DoubleToString(g_Reward_RiskRatio, 2)
   ""
   "Max Consecutive Wins: " + g_MaxConsecutiveWins
   "Max Consecutive Losses: " + g_MaxConsecutiveLosses
   "Current Win Streak: " + g_ConsecutiveWins
   ""
   "Current Drawdown: " + DoubleToString(g_Drawdown, 2) + "%"
   "Max Drawdown: " + DoubleToString(g_MaxDrawdown, 2) + "%"
   "================================"
   ```

10. Store Statistics to Array:
    - Create g_TradeHistory[] array to store each trade:
      - Trade[i].EntryPrice
      - Trade[i].ExitPrice
      - Trade[i].Pips
      - Trade[i].Profit
      - Trade[i].Type (1=LONG, -1=SHORT)
      - Trade[i].Date (bar time)
```

**توضیح فارسی:**
ردیابی آمار:
- **تعداد معاملات**: برد/ببازید/درصد
- **سود/زیان**: کل سود، کل زیان، خالص
- **میانگین**: میانگین سود هر معامله، میانگین زیان
- **Profit Factor**: درصد سودآوری (بالاتر = بهتر)
- **Drawdown**: بیشترین افت توازن
- **Pips**: کل پیپ‌های برده شده/باخته شده

---

### **PROMPT 13.2: Display Real-Time Dashboard**

```
Create a function in MQL5 that displays real-time trading dashboard on XAUUSD chart.

Requirements:
1. Function name: DisplayDashboard()
2. Dashboard should update EVERY BAR (real-time)
3. Dashboard Position: Top-Right corner of chart

4. Dashboard Components:

   Component 1: Account Status
   - Balance: $[current account balance]
   - Equity: $[current equity]
   - Free Margin: $[available margin]
   - Drawdown: [X.XX]% / Max: [Y.YY]%

   Component 2: Current Trade Status
   - Status: [OPEN / CLOSED / WAITING]
   - Entry: $[entry price]
   - Current: $[current price]
   - P&L: $[profit/loss] ([X.XX]%)
   - Bars in Trade: [number]

   Component 3: Today's Statistics
   - Trades: [count] (W:[wins] | L:[losses])
   - Win Rate: [X.XX]%
   - Today P&L: $[total]
   - Pips: [+/-number]

   Component 4: Signal Status
   - Last Signal: [LONG / SHORT / NONE]
   - Confidence: [X.XX]%
   - Time Since Signal: [number] bars

   Component 5: Risk Management
   - Position Size: [X.XXX] lots
   - Risk per Trade: [X.XX]%
   - SL Distance: [number] pips
   - TP Distance: [number] pips

5. Color Coding:
   - Profit: GREEN text
   - Loss: RED text
   - Neutral: GRAY text
   - Alert: YELLOW/ORANGE text

6. Display Code Example:
   ```
   ObjectCreate("Dashboard", OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, "Dashboard", OBJPROP_XDISTANCE, 20);
   ObjectSetInteger(0, "Dashboard", OBJPROP_YDISTANCE, 20);
   ObjectSetString(0, "Dashboard", OBJPROP_TEXT, 
       "===== TRADING DASHBOARD =====\n" +
       "Balance: $" + DoubleToString(AccountInfoDouble(ACCOUNT_BALANCE), 2) + "\n" +
       "Equity: $" + DoubleToString(AccountInfoDouble(ACCOUNT_EQUITY), 2) + "\n" +
       "Drawdown: " + DoubleToString(g_Drawdown, 2) + "%\n" +
       "\n" +
       "Trades Today: " + IntegerToString(g_TotalTrades) + "\n" +
       "Win Rate: " + DoubleToString(g_Win_Percent, 1) + "%\n" +
       "Net P&L: $" + DoubleToString(g_NetProfit, 2) + "\n" +
       "==============================");
   
   ObjectSetString(0, "Dashboard", OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, "Dashboard", OBJPROP_FONTSIZE, 10);
   ObjectSetInteger(0, "Dashboard", OBJPROP_COLOR, 
       g_NetProfit >= 0 ? clrGreen : clrRed);
   ```

7. Update Dashboard Every Bar:
   - Call DisplayDashboard() in OnTick()
   - Delete old dashboard
   - Create new dashboard with updated values
   - Refresh every 1 second minimum

8. Additional Features:
   - Display live bid/ask spread
   - Show current time zone
   - Display next key support/resistance levels
   - Show expected economic events (if integrated)
```

**توضیح فارسی:**
نمایش داشبورد زنده:
- **وضعیت حساب**: بیلانس، drawdown
- **وضعیت معامله**: ورود، خروج، سود/زیان
- **آمار امروز**: تعداد معاملات، win rate، P&L
- **وضعیت سیگنال**: آخرین سیگنال، اعتماد
- **مدیریت ریسک**: اندازه لات، SL، TP

---

# 📌 STEP 14: TESTING & OPTIMIZATION
## تست و بهینه‌سازی

### **PROMPT 14.1: Backtest Performance Report**

```
Create a function in MQL5 that generates a comprehensive backtest performance report on XAUUSD.

Requirements:
1. Function name: GenerateBacktestReport()
2. This report should be generated AFTER backtest is complete
3. Report should include ONLY TESTED DATA (not forward-looking)

4. Report Sections:

   Section A: Overview
   - Symbol: XAUUSD
   - Timeframe: [H1 / H4 / D1 - whatever was used]
   - Period: [From Date] to [To Date]
   - Total Bars Analyzed: [number]
   - Total Trades Executed: [number]

   Section B: Trade Summary
   - Total Trades: [count]
   - Winning Trades: [count] ([win%])
   - Losing Trades: [count] ([loss%])
   - Win/Loss Ratio: [X.XX]
   - Profit Factor: [X.XX] (Goal: >= 1.5)

   Section C: Financial Results
   - Starting Balance: $[amount]
   - Ending Balance: $[amount]
   - Gross Profit: $[amount]
   - Gross Loss: -$[amount]
   - Net Profit: $[amount]
   - Return on Account: [X.XX]%
   - Return per Trade: $[amount]

   Section D: Risk Metrics
   - Maximum Drawdown: [X.XX]%
   - Drawdown in $: $[amount]
   - Consecutive Losses (max): [count]
   - Recovery Time (bars): [number]
   - Largest Win: $[amount] ([number] pips)
   - Largest Loss: -$[amount] ([number] pips)

   Section E: Average Trade Statistics
   - Average Win: $[amount]
   - Average Loss: -$[amount]
   - Reward/Risk Ratio: [X.XX] (Goal: >= 1.5)
   - Average Pips per Trade: [number]
   - Average Bars per Trade: [number]

   Section F: Efficiency Metrics
   - Profitability Index: [X.XX] (Net Profit / Max Drawdown)
   - Sharpe Ratio: [X.XX] (Goal: >= 1.0)
   - Sortino Ratio: [X.XX] (Goal: >= 1.5)
   - CAGR: [X.XX]% (Compound Annual Growth Rate)

   Section G: Confidence Levels
   - Trades with 100% Confidence: [count]
   - Trades with 80% Confidence: [count]
   - Trades with 60% Confidence: [count]
   - Total High-Confidence Trades: [count]

5. Performance Evaluation:
   - IF Profit Factor >= 2.0: EXCELLENT ✓
   - IF Profit Factor >= 1.5: GOOD ✓
   - IF Profit Factor >= 1.0: ACCEPTABLE
   - IF Profit Factor < 1.0: POOR ✗ (needs improvement)
   
   - IF Win Rate >= 60%: STRONG ✓
   - IF Win Rate >= 50%: ACCEPTABLE
   - IF Win Rate < 50%: WEAK ✗

   - IF Max Drawdown <= 10%: EXCELLENT ✓
   - IF Max Drawdown <= 20%: GOOD ✓
   - IF Max Drawdown > 25%: HIGH RISK ✗

6. Quality Checks:
   - Minimum trades in backtest: 50 (less than 50 = not enough data)
   - Minimum win rate: 45% (below this = strategy not viable)
   - Maximum consecutive losses: 5 (more than 5 = risky)

7. Output Format:
   - Save report to file: "[Symbol]_[Timeframe]_Backtest_Report.txt"
   - Also display in Alert box
   - Include timestamp of report generation

8. Sample Output:
   ```
   ============================================
   XAUUSD H4 BACKTEST REPORT
   ============================================
   Period: 2023-01-01 to 2024-01-01
   Total Bars: 2184
   Total Trades: 87
   
   RESULTS:
   Win Rate: 58.6% (51 wins, 36 losses)
   Net Profit: $4,320
   Profit Factor: 1.87
   Max Drawdown: 12.4%
   
   EVALUATION: GOOD ✓
   Ready for forward testing
   ============================================
   ```
```

**توضیح فارسی:**
گزارش بک‌تست:
- **خلاصه**: مدت زمان، تعداد معاملات
- **نتایج مالی**: سود خالص، return %
- **معیارهای ریسک**: max drawdown، بیشترین زیان
- **مقاومت**: win rate، profit factor
- **نتیجه**: EXCELLENT / GOOD / ACCEPTABLE / POOR

---

### **PROMPT 14.2: Forward Testing Checklist**

```
Create a checklist in MQL5 for FORWARD TESTING on XAUUSD (live data, demo account).

Requirements:
1. Function name: ForwardTestingChecklist()
2. Run this BEFORE starting forward testing on demo account

3. Pre-Forward Test Checks:

   [ ] 1. Backtest Results Valid?
       - Profit Factor >= 1.5? YES / NO
       - Win Rate >= 50%? YES / NO
       - Max Drawdown <= 20%? YES / NO
       - Minimum 50 trades? YES / NO
       → If ANY is NO: DO NOT proceed with forward test

   [ ] 2. Code Quality Check
       - All functions compiled without errors? YES / NO
       - No uninitialized variables? YES / NO
       - All global variables declared? YES / NO
       - Proper error handling in place? YES / NO

   [ ] 3. Settings Verification
       - Trading hours set correctly? YES / NO
       - Risk per trade: 1-2%? YES / NO
       - Lot size calculation working? YES / NO
       - Timeframe appropriate? YES / NO

   [ ] 4. Chart Display Check
       - All elements rendering correctly? YES / NO
       - Dashboard updating real-time? YES / NO
       - Signals clear and visible? YES / NO
       - No overlapping objects? YES / NO

   [ ] 5. Alert System Ready?
       - Sound alerts enabled? YES / NO
       - Email alerts set up (optional)? YES / NO
       - Terminal notifications working? YES / NO

   [ ] 6. Account Setup
       - Demo account created? YES / NO
       - Sufficient balance for testing? YES / NO
       - Broker allows automated trading? YES / NO
       - Enough history data downloaded? YES / NO

   [ ] 7. Market Conditions
       - Market is currently trending (not consolidating)? YES / NO
       - Volatility is normal (not extreme)? YES / NO
       - Economic events coming up? YES / NO

   [ ] 8. Documentation Ready?
       - Backtest report saved? YES / NO
       - Strategy parameters documented? YES / NO
       - Entry/Exit rules clearly defined? YES / NO

4. Forward Testing Schedule:
   - Phase 1: 2 weeks on demo (verify consistency)
   - Phase 2: 1 month on demo (collect 50+ trades)
   - Phase 3: If Phase 2 is successful, consider small live account

5. Forward Testing Goals:
   - Consistency: Results within 80% of backtest?
   - Stability: Win rate stays above 50%?
   - Drawdown: Stays below maximum predicted?
   - No overfitting: Strategy works on different markets?

6. Alert When Forward Testing Starts:
   - Alert("FORWARD TESTING STARTED!")
   - Alert("Remember: Backtest results may differ from live trading")
   - Alert("Target: 50+ trades over 4-8 weeks")
   - Alert("Stop if profit factor drops below 1.3")

7. Auto-Pause Conditions:
   - IF consecutive losses >= 5: Auto-pause 1 day
   - IF drawdown > backtest max drawdown * 1.5: Stop trading immediately
   - IF win rate drops below 40%: Review strategy
```

**توضیح فارسی:**
چک لیست تست رو به جلو:
- ✅ نتایج بک‌تست خوب بود؟
- ✅ کد بدون خطا کامپایل شد؟
- ✅ تنظیمات صحیح است؟
- ✅ سیستم هشدار فعال است؟
- ✅ حساب دمو آماده است؟
- ✅ بازار مناسب برای تست است؟

---

# 📌 STEP 15: MAINTENANCE & MONITORING
## نگهداری و نظارت مستمر

### **PROMPT 15.1: Daily Performance Review**

```
Create a function in MQL5 for DAILY PERFORMANCE REVIEW on XAUUSD.

Requirements:
1. Function name: DailyPerformanceReview()
2. Run this function ONCE at end of each trading day (e.g., 22:00 GMT)

3. Daily Report Should Include:

   Report Section 1: Today's Summary
   - Date: [YYYY-MM-DD]
   - Timeframe Used: [H1 / H4 / D1]
   - Market Conditions: [TRENDING UP / TRENDING DOWN / CONSOLIDATING]
   - Volatility Level: [LOW / NORMAL / HIGH / EXTREME]

   Report Section 2: Trades Executed Today
   - Total Trades Today: [count]
   - Winning Trades: [count] ([win%])
   - Losing Trades: [count] ([loss%])
   - Breakeven Trades: [count]

   Report Section 3: Financial Performance
   - Daily P&L: $[amount]
   - Daily Pips: [+/-number]
   - Largest Win: $[amount]
   - Largest Loss: -$[amount]
   - Average Trade Value: $[amount]

   Report Section 4: Quality Metrics
   - Best Trade (Confidence): [X%] - $[amount]
   - Worst Trade (Confidence): [X%] - -$[amount]
   - Skipped Signals: [count]
   - Paused Trading Time: [hours:minutes]

   Report Section 5: Cumulative Performance
   - Total Trades (This Week): [count]
   - Win Rate (This Week): [X.XX%]
   - Weekly P&L: $[amount]
   - Weekly Pips: [+/-number]

   Report Section 6: Risk Assessment
   - Max Drawdown Today: [X.XX%]
   - Current Account Balance: $[amount]
   - Current Drawdown: [X.XX%]
   - Remaining Risk Capacity: [X.XX%]

   Report Section 7: Tomorrow's Forecast
   - Expected Market: [BULLISH / BEARISH / NEUTRAL]
   - Key Support Level: $[price]
   - Key Resistance Level: $[price]
   - Important Events: [none / list events]

4. Quality Assessment:
   - Performance Assessment:
     ```
     IF Daily P&L > $200: EXCELLENT (5/5) ★★★★★
     IF Daily P&L $100-200: GOOD (4/5) ★★★★
     IF Daily P&L $0-100: ACCEPTABLE (3/5) ★★★
     IF Daily P&L -$50 to 0: BELOW TARGET (2/5) ★★
     IF Daily P&L < -$50: POOR (1/5) ★
     ```

5. Action Items for Tomorrow:
   - IF Win Rate < 50% Today: Review signal generation logic
   - IF Max Drawdown > predicted: Check SL placement
   - IF Skipped Signals > 5: Check signal filters
   - IF Paused Trading > 2 hours: Review risk management rules

6. Output Format:
   - File: "XAUUSD_[DATE]_Daily_Review.txt"
   - Also display in Alert
   - Email report (if integrated)

7. Auto-Save Log:
   ```
   Daily Review automatically appends to:
   "XAUUSD_Weekly_Log.txt"
   
   This creates a continuous log file for monthly analysis
   ```

8. Sample Daily Report:
   ```
   ========================================
   XAUUSD DAILY PERFORMANCE REVIEW
   Date: 2024-01-15
   ========================================
   
   TRADES TODAY: 4
   Wins: 3 (75%), Losses: 1 (25%)
   
   FINANCIAL RESULTS:
   Daily P&L: +$520 ✓
   Daily Pips: +145
   
   RATING: EXCELLENT (5/5) ★★★★★
   
   TOMORROW'S FOCUS:
   - Expect consolidation
   - Watch resistance at 2062.50
   - No major events scheduled
   ========================================
   ```
```

**توضیح فارسی:**
بررسی عملکرد روزانه:
- **خلاصه**: معاملات روز، سود/زیان
- **کیفیت**: win rate، بهترین/بدترین معامله
- **ریسک**: max drawdown، باقی‌مانده ریسک
- **پیش‌بینی**: روند فردا، سطوح کلیدی
- **نمره**: از 1 تا 5 ستاره

---

## 📊 CHART DISPLAY SUMMARY
## خلاصه نمایش روی چارت

```
توصیف نمایش تمام عناصر استراتژی روی چارت XAUUSD:

1️⃣ STRUCTURE (ساختار بازار)
   ├─ شمع‌های آبی (Bullish Trend)
   ├─ شمع‌های قرمز (Bearish Trend)
   └─ Swing Points: نقاط آبی (Low) و قرمز (High)

2️⃣ BOS & CHoCH
   ├─ خط توپر آبی (Bullish BOS)
   ├─ خط توپر قرمز (Bearish BOS)
   ├─ خط نقطه‌چین آبی (Bullish CHoCH)
   └─ خط نقطه‌چین قرمز (Bearish CHoCH)

3️⃣ ORDER BLOCKS
   ├─ مستطیل آبی روشن + برچسب "BullishOB"
   └─ مستطیل قرمز روشن + برچسب "BearishOB"

4️⃣ FAIR VALUE GAPS
   ├─ مستطیل سبز (Bullish FVG) + برچسب "FVG↓"
   └─ مستطیل قرمز تیره (Bearish FVG) + برچسب "FVG↑"

5️⃣ EQUAL HIGHS/LOWS
   ├─ خط نقطه‌چین قرمز (EQH) + برچسب "EQH"
   └─ خط نقطه‌چین آبی (EQL) + برچسب "EQL"

6️⃣ ZONES
   ├─ مستطیل قرمز شفاف (Premium Zone) + برچسب "PREMIUM"
   ├─ مستطیل خاکستری (Equilibrium Zone) + برچسب "EQ"
   └─ مستطیل آبی شفاف (Discount Zone) + برچسب "DISCOUNT"

7️⃣ SIGNALS
   ├─ دایره آبی + فلش بالا: LONG Signal
   ├─ دایره قرمز + فلش پایین: SHORT Signal
   └─ درصد اعتماد کنار هر سیگنال

8️⃣ ENTRY/EXIT
   ├─ خط سبز (Entry Price)
   ├─ خط قرمز نقطه‌چین (SL)
   ├─ خط سبز (TP)
   ├─ علامت ✓ سبز: معامله برده شده
   └─ علامت ✗ قرمز: معامله باخته شد

9️⃣ TRADES
   ├─ خط عمودی آبی (LONG open to close)
   ├─ خط عمودی قرمز (SHORT open to close)
   ├─ P&L سبز (سود) یا قرمز (زیان) در هر معامله
   └─ تعداد شمع‌های سپری شده از ورود

🔟 DASHBOARD (گوشه راست بالا)
   ├─ Balance: $
   ├─ Equity: $
   ├─ P&L Today: $
   ├─ Win Rate: %
   ├─ Drawdown: %
   └─ Current Trade Status: OPEN/CLOSED/WAITING
```

---

## ✅ IMPLEMENTATION CHECKLIST

```
✓ تمام 15 prompt آماده شده‌اند
✓ هر prompt شامل توضیحات فارسی است
✓ نمایش روی چارت توضیح داده شده است
✓ بدون تست از طرف مدل (تست دستی)
✓ مبتنی بر استراتژی Pine Script دقیق
✓ شامل Risk Management کامل
✓ شامل Performance Tracking
✓ شامل Daily Review و Forward Testing
✓ آماده برای استفاده در Codex
```

---

**نکات مهم برای پیاده‌سازی:**

1. **ترتیب پیاده‌سازی**: از مرحله 1 شروع کنید، بعد 2، بعد 3... (وابستگی دارند)
2. **تست دستی**: هر مرحله را روی history و demo تست کنید
3. **Global Variables**: تمام متغیرهای global را در شروع کد declare کنید
4. **Performance**: از array‌ها برای ذخیره‌سازی تاریخچه استفاده کنید
5. **Safety**: همیشه SL و TP را تعیین کنید قبل از ورود به معامله


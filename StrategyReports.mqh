struct PositionResult
{
   ulong id;
   double net, openedVolume, closedVolume;
   datetime closed;
   ENUM_DEAL_REASON reason;
};

PositionResult results[];

void TrackTradingStats()
{
   if(!HistorySelect(0, TimeCurrent())) return;
   ArrayResize(results, 0);
   closedCount = wins = losses = lossStreak = maxLossStreak = 0;
   grossWin = grossLoss = largestWin = largestLoss = 0;
   const int count = HistoryDealsTotal();
   for(int i = 0; i < count; ++i)
   {
      const ulong deal = HistoryDealGetTicket(i);
      if(HistoryDealGetString(deal, DEAL_SYMBOL) != _Symbol) continue;
      const ulong id = (ulong)HistoryDealGetInteger(deal, DEAL_POSITION_ID);
      if(id == 0) continue;
      const ENUM_DEAL_ENTRY kind = (ENUM_DEAL_ENTRY)HistoryDealGetInteger(deal, DEAL_ENTRY);
      const double volume = HistoryDealGetDouble(deal, DEAL_VOLUME);
      int index = 0;
      while(index < ArraySize(results) && results[index].id != id) ++index;
      if(index == ArraySize(results))
      {
         if(kind != DEAL_ENTRY_IN || (ulong)HistoryDealGetInteger(deal, DEAL_MAGIC) != InpMagic ||
            ArrayResize(results, index + 1) != index + 1) continue;
         ZeroMemory(results[index]);
         results[index].id = id;
      }
      results[index].net += HistoryDealGetDouble(deal, DEAL_PROFIT) +
                            HistoryDealGetDouble(deal, DEAL_COMMISSION) +
                            HistoryDealGetDouble(deal, DEAL_SWAP) +
                            HistoryDealGetDouble(deal, DEAL_FEE);
      if(kind == DEAL_ENTRY_IN) results[index].openedVolume += volume;
      if(kind != DEAL_ENTRY_OUT && kind != DEAL_ENTRY_OUT_BY) continue;
      results[index].closedVolume += volume;
      if(results[index].closedVolume + 1e-8 < results[index].openedVolume) continue;
      results[index].closed = (datetime)HistoryDealGetInteger(deal, DEAL_TIME);
      results[index].reason = (ENUM_DEAL_REASON)HistoryDealGetInteger(deal, DEAL_REASON);
      const double net = results[index].net;
      ++closedCount;
      if(net > 0) { ++wins; grossWin += net; largestWin = MathMax(largestWin, net); }
      if(net < 0) { ++losses; grossLoss -= net; largestLoss = MathMin(largestLoss, net); }
      lossStreak = net < 0 ? lossStreak + 1 : 0;
      maxLossStreak = MathMax(maxLossStreak, lossStreak);
      if(lossStreak >= 3)
      {
         const datetime nextDay = (datetime)((long)results[index].closed / 86400 * 86400 + 86400);
         const datetime resume = lossStreak >= 5 ? results[index].closed + 86400 : nextDay;
         if(resume > pauseUntil) pauseUntil = resume;
      }
   }
}

void OnTradeTransaction(const MqlTradeTransaction &event,
                        const MqlTradeRequest &request, const MqlTradeResult &result)
{
   if(event.type != TRADE_TRANSACTION_DEAL_ADD || !HistoryDealSelect(event.deal) ||
      HistoryDealGetString(event.deal, DEAL_SYMBOL) != _Symbol)
      return;
   const ulong position = (ulong)HistoryDealGetInteger(event.deal, DEAL_POSITION_ID);
   TrackTradingStats();
   for(int i = 0; i < ArraySize(results); ++i)
   {
      if(results[i].id != position || results[i].closed == 0) continue;
      if(results[i].reason == DEAL_REASON_TP) CloseTrade_AtTP(results[i].net);
      if(results[i].reason == DEAL_REASON_SL) CloseTrade_AtSL(results[i].net);
      ObjectDelete(0, "TradeAi_OpenTrade");
      break;
   }
}

string PeriodSummary(const datetime from, const datetime until)
{
   int total = 0, profitable = 0, losing = 0;
   double net = 0;
   for(int i = 0; i < ArraySize(results); ++i)
   {
      if(results[i].closed < from || results[i].closed >= until) continue;
      ++total;
      if(results[i].net > 0) ++profitable;
      if(results[i].net < 0) ++losing;
      net += results[i].net;
   }
   return StringFormat("Trades %d | Wins %d | Losses %d | Net %.2f",
                       total, profitable, losing, net);
}

void DisplayDashboard()
{
   const bool active = OwnPosition();
   const datetime today = iTime(_Symbol, PERIOD_D1, 0);
   const double rate = closedCount ? 100.0 * wins / closedCount : 0;
   Comment(StringFormat("TradeAi %s %s\nBalance %.2f | Equity %.2f | Free margin %.2f\n"
                        "Max drawdown %.2f%% | Win rate %.1f%% | Fixed lot %.2f\n"
                        "Today  %s\nSignal confidence %.0f%% | Spread %d points\n%s",
                        _Symbol, EnumToString(_Period), AccountInfoDouble(ACCOUNT_BALANCE),
                        AccountInfoDouble(ACCOUNT_EQUITY), AccountInfoDouble(ACCOUNT_MARGIN_FREE),
                        maxDrawdown, rate, InpFixedLot, PeriodSummary(today, TimeCurrent() + 1),
                        signalConfidence, (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD),
                        active ? StringFormat("Open | Entry %.2f | P&L %.2f | SL %.2f | TP %.2f",
                        PositionGetDouble(POSITION_PRICE_OPEN), PositionGetDouble(POSITION_PROFIT),
                        PositionGetDouble(POSITION_SL), PositionGetDouble(POSITION_TP)) : "Waiting"));
}

bool WriteReport(const string file, const string report, const bool append = false)
{
   const int flags = FILE_TXT | FILE_WRITE | FILE_SHARE_READ | (append ? FILE_READ : 0);
   const int handle = FileOpen(file, flags);
   if(handle == INVALID_HANDLE) { Print("Report save failed: ", file, " ", GetLastError()); return false; }
   if(append) FileSeek(handle, 0, SEEK_END);
   const uint written = FileWriteString(handle, report + "\r\n");
   FileClose(handle);
   return written > 0;
}

double GenerateBacktestReport()
{
   TrackTradingStats();
   const double factor = TesterStatistics(STAT_PROFIT_FACTOR);
   const double initial = TesterStatistics(STAT_INITIAL_DEPOSIT);
   const double net = TesterStatistics(STAT_PROFIT);
   const double winRate = closedCount ? 100.0 * wins / closedCount : 0;
   const double drawdown = TesterStatistics(STAT_EQUITY_DDREL_PERCENT);
   const double averageWin = wins ? grossWin / wins : 0;
   const double averageLoss = losses ? grossLoss / losses : 0;
   const double moneyDrawdown = TesterStatistics(STAT_EQUITY_DD);
   const double years = (TimeCurrent() - started) / (365.25 * 86400);
   const double cagr = initial > 0 && initial + net > 0 && years > 0 ?
                       (MathPow((initial + net) / initial, 1 / years) - 1) * 100 : 0;
   const string assessment = closedCount >= 50 && factor >= 1.5 && winRate >= 50 && drawdown <= 20
                             ? "Passed demo thresholds" : "Demo thresholds pending";
   const string report = StringFormat(
      "%s %s BACKTEST\r\n%s to %s | Bars %d\r\n"
      "Trades %d | Wins %d | Losses %d | Win rate %.2f%%\r\n"
      "Initial %.2f | Final %.2f | Gross wins %.2f | Gross losses %.2f | Net %.2f | Return %.2f%%\r\n"
      "Profit factor %.2f | Sharpe %.2f | Equity drawdown %.2f%% / %.2f\r\n"
      "Maximum loss streak %d | Largest win %.2f | Largest loss %.2f\r\n"
      "Average win %.2f | Average loss %.2f | Realized reward/risk %.2f\r\n"
      "Net per trade %.2f | Net / drawdown %.2f | CAGR %.2f%%\r\n%s",
      _Symbol, EnumToString(_Period), TimeToString(started), TimeToString(TimeCurrent()), barsAnalyzed,
      closedCount, wins, losses, winRate, initial, initial + net, grossWin, grossLoss, net,
      initial > 0 ? 100 * net / initial : 0, factor, TesterStatistics(STAT_SHARPE_RATIO),
      drawdown, moneyDrawdown, maxLossStreak, largestWin, largestLoss,
      averageWin, averageLoss, averageLoss > 0 ? averageWin / averageLoss : 0,
      closedCount ? net / closedCount : 0, moneyDrawdown > 0 ? net / moneyDrawdown : 0,
      cagr, assessment);
   WriteReport(_Symbol + "_" + EnumToString(_Period) + "_Backtest_Report.txt", report);
   Print(report);
   return net;
}

void DailyPerformanceReview()
{
   const datetime now = TimeCurrent();
   const datetime day = iTime(_Symbol, PERIOD_D1, 0);
   if(day == 0) return;
   if(previousReview == 0) previousReview = day;
   if(day <= previousReview) return;
   const datetime week = iTime(_Symbol, PERIOD_W1, 0);
   const string date = TimeToString(previousReview, TIME_DATE);
   const string report = StringFormat("%s %s Daily review\r\n%s\r\nWeek to date  %s\r\n"
                                      "Balance %.2f | Session max drawdown %.2f%% | Trend %d",
                                      _Symbol, date, PeriodSummary(previousReview, day),
                                      PeriodSummary(week < day ? week : iTime(_Symbol, PERIOD_W1, 1), day),
                                      AccountInfoDouble(ACCOUNT_BALANCE), maxDrawdown, g_MarketTrend);
   if(WriteReport(_Symbol + "_" + date + "_Daily_Review.txt", report))
   {
      previousReview = day;
      WriteReport(_Symbol + "_Weekly_Log.txt", report, true);
      if(!MQLInfoInteger(MQL_TESTER)) Alert(report);
   }
}

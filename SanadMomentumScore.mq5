//+------------------------------------------------------------------+
//| SanadMomentumScore.mq5                                           |
//| Composite indicator built by Khaled's Trading Agent:             |
//| trend (EMA21 vs EMA50 / ATR) + RSI + distance from EMA21.        |
//| Range -100..+100. Above +35 = bullish pressure, below -35 =      |
//| bearish pressure. Educational tool, not a profit guarantee.      |
//+------------------------------------------------------------------+
#property copyright "Sanad Trading Agent"
#property version   "1.10"
#property indicator_separate_window
#property indicator_buffers 1
#property indicator_plots   1
#property indicator_label1  "Sanad Score"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrGoldenrod
#property indicator_width1  2
#property indicator_level1  35
#property indicator_level2  -35
#property indicator_level3  0

double ScoreBuffer[];
int hEma21, hEma50, hRsi, hAtr;

int OnInit()
{
   SetIndexBuffer(0, ScoreBuffer, INDICATOR_DATA);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   hEma21 = iMA(_Symbol, PERIOD_CURRENT, 21, 0, MODE_EMA, PRICE_CLOSE);
   hEma50 = iMA(_Symbol, PERIOD_CURRENT, 50, 0, MODE_EMA, PRICE_CLOSE);
   hRsi   = iRSI(_Symbol, PERIOD_CURRENT, 14, PRICE_CLOSE);
   hAtr   = iATR(_Symbol, PERIOD_CURRENT, 14);
   if(hEma21 == INVALID_HANDLE || hEma50 == INVALID_HANDLE ||
      hRsi == INVALID_HANDLE || hAtr == INVALID_HANDLE)
   {
      Print("Sanad Momentum: indicator handle creation failed, error ", GetLastError());
      return INIT_FAILED;
   }
   IndicatorSetString(INDICATOR_SHORTNAME, "Sanad Momentum Score");
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   if(hEma21 != INVALID_HANDLE) IndicatorRelease(hEma21);
   if(hEma50 != INVALID_HANDLE) IndicatorRelease(hEma50);
   if(hRsi   != INVALID_HANDLE) IndicatorRelease(hRsi);
   if(hAtr   != INVALID_HANDLE) IndicatorRelease(hAtr);
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   if(rates_total < 61) return 0;
   int start = MathMax(prev_calculated - 1, 60);
   if(prev_calculated == 0)
      for(int i = 0; i < 60 && i < rates_total; i++) ScoreBuffer[i] = EMPTY_VALUE;

   for(int i = start; i < rates_total; i++)
   {
      int shift = rates_total - 1 - i;
      double ema21[1], ema50[1], rsi[1], atr[1];
      if(CopyBuffer(hEma21, 0, shift, 1, ema21) < 1 ||
         CopyBuffer(hEma50, 0, shift, 1, ema50) < 1 ||
         CopyBuffer(hRsi,   0, shift, 1, rsi)   < 1 ||
         CopyBuffer(hAtr,   0, shift, 1, atr)   < 1 ||
         ema21[0] == EMPTY_VALUE || ema50[0] == EMPTY_VALUE ||
         rsi[0] == EMPTY_VALUE || atr[0] <= 0)
      {
         ScoreBuffer[i] = EMPTY_VALUE;
         continue;
      }
      double trend   = MathMax(-1.0, MathMin(1.0, (ema21[0] - ema50[0]) / (2.0 * atr[0]))) * 45.0;
      double rsiPart = ((rsi[0] - 50.0) / 50.0) * 35.0;
      double dist    = MathMax(-1.0, MathMin(1.0, (close[i] - ema21[0]) / (2.0 * atr[0]))) * 20.0;
      ScoreBuffer[i] = trend + rsiPart + dist;
   }
   return rates_total;
}
//+------------------------------------------------------------------+

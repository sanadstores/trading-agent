//+------------------------------------------------------------------+
//| SanadMomentumScore.mq5                                           |
//| Composite indicator built by Khaled's Trading Agent:             |
//| trend (EMA21 vs EMA50 / ATR) + RSI + distance from EMA21.        |
//| Range -100..+100. Above +35 = bullish pressure, below -35 =      |
//| bearish pressure. Educational tool, not a profit guarantee.      |
//+------------------------------------------------------------------+
#property copyright "Sanad Trading Agent"
#property version   "1.00"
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
   hEma21 = iMA(_Symbol, PERIOD_CURRENT, 21, 0, MODE_EMA, PRICE_CLOSE);
   hEma50 = iMA(_Symbol, PERIOD_CURRENT, 50, 0, MODE_EMA, PRICE_CLOSE);
   hRsi   = iRSI(_Symbol, PERIOD_CURRENT, 14, PRICE_CLOSE);
   hAtr   = iATR(_Symbol, PERIOD_CURRENT, 14);
   IndicatorSetString(INDICATOR_SHORTNAME, "Sanad Momentum Score");
   return INIT_SUCCEEDED;
}

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
{
   int start = MathMax(prev_calculated - 1, 60);
   for(int i = start; i < rates_total; i++)
   {
      int shift = rates_total - 1 - i;
      double ema21[1], ema50[1], rsi[1], atr[1];
      CopyBuffer(hEma21, 0, shift, 1, ema21);
      CopyBuffer(hEma50, 0, shift, 1, ema50);
      CopyBuffer(hRsi,   0, shift, 1, rsi);
      CopyBuffer(hAtr,   0, shift, 1, atr);
      if(atr[0] <= 0) { ScoreBuffer[i] = 0; continue; }
      double trend = MathMax(-1, MathMin(1, (ema21[0] - ema50[0]) / (2 * atr[0]))) * 45;
      double rsiPart = ((rsi[0] - 50) / 50) * 35;
      double dist = MathMax(-1, MathMin(1, (close[i] - ema21[0]) / (2 * atr[0]))) * 20;
      ScoreBuffer[i] = trend + rsiPart + dist;
   }
   return rates_total;
}
//+------------------------------------------------------------------+

import 'package:fintrack_flutter/state_object/cash_state.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LineChartCard extends StatefulWidget {
  const LineChartCard({super.key});

  @override
  State<LineChartCard> createState() => _LineChartCardState();
}

class _LineChartCardState extends State<LineChartCard> {
  static const _monthLabels = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Card header ──────────────────────────────────
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              'Income vs Spending',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),

          // ── Legend ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                _legendItem(AppColors.primary, 'Income', dashed: false),
                const SizedBox(width: 16),
                _legendItem(AppColors.expense, 'Spending', dashed: true),
              ],
            ),
          ),

          // ── Line chart ───────────────────────────────────
          SizedBox(
            height: 180,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 16, 16),
              child: 
                Consumer<CashState>(builder: (context,provider,child){
                  return provider.isLoading?const CircularProgressIndicator():
                                LineChart(
                LineChartData(
                  minY: _lineMinY(provider.incomeData,provider.lineSpendingData),
                  maxY: _lineMaxY(provider.incomeData,provider.lineSpendingData),
                  lineTouchData: LineTouchData(enabled: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 500,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.grey.withValues(alpha: 0.1),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 44,
                        interval: 500,
                        getTitlesWidget: (value, meta) => Text(
                          '\$${(value / 1000).toStringAsFixed(1)}k',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx >= 0 && idx < _monthLabels.length) {
                            if (idx % 2 != 0) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                _monthLabels[idx],
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 10,
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    // Income line — solid blue
                    LineChartBarData(
                      spots: List.generate(
                        provider.incomeData.length,
                        (i) => FlSpot(i.toDouble(), (provider.incomeData[i])),
                      ),
                      isCurved: true,
                      curveSmoothness: 0.35,
                      color: AppColors.primary,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                    ),
                    // Spending line — dashed red
                    LineChartBarData(
                      spots: List.generate(
                        provider.lineSpendingData.length,
                        (i) => FlSpot(i.toDouble(), (provider.lineSpendingData[i])),
                      ),
                      isCurved: true,
                      curveSmoothness: 0.35,
                      color: AppColors.expense,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      dashArray: [5, 4],
                    ),
                  ],
                ),
              );
                }),
            ),
          ),
        ],
      ),
    );
  }
}
  double _lineMinY(List<double> incomeData, List<double> lineSpendingData){
    final all = [...incomeData, ...lineSpendingData];
    if (all.isEmpty) return 0.0;
    final min = all.reduce((a, b) => a < b? a : b);
    // Pad away from zero regardless of sign - multiplying a negative min by 0.9
    // moves it *toward* zero, which clips the chart above real data points.
    return (min <= 0 ? min * 1.1 : min * 0.9).floorToDouble();
  }

  double _lineMaxY(List<double> incomeData, List<double> lineSpendingData) {
    final all = [...incomeData, ...lineSpendingData];
    if (all.isEmpty) return 100.0;
    final max = all.reduce((a, b) => (a) > (b) ? a : b);
    return (max >= 0 ? max * 1.1 : max * 0.9).ceilToDouble();
  }


Widget _legendItem(Color color, String label, {required bool dashed}) {
  return Row(
    children: [
      SizedBox(
        width: 20,
        child: CustomPaint(
          painter: _DashLinePainter(color: color, dashed: dashed),
          size: const Size(20, 2),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
    ],
  );
}

class _DashLinePainter extends CustomPainter {
  final Color color;
  final bool dashed;
  const _DashLinePainter({required this.color, required this.dashed});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;

    if (!dashed) {
      canvas.drawLine(
        Offset(0, size.height / 2),
        Offset(size.width, size.height / 2),
        paint,
      );
    } else {
      double x = 0;
      const dashWidth = 4.0;
      const dashGap = 3.0;
      while (x < size.width) {
        canvas.drawLine(
          Offset(x, size.height / 2),
          Offset(x + dashWidth, size.height / 2),
          paint,
        );
        x += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashLinePainter old) =>
      old.color != color || old.dashed != dashed;
}
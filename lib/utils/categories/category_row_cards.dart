import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/categories/header_childs.dart';

class CategoryRowCard extends StatelessWidget {
  final String emoji;
  final String categoryName;
  final int transactionCount;
  final String totalSpent;
  final double monthOverMonthChange;
  final List<double> monthlyTrend; // last 4 months oldest → newest

  const CategoryRowCard({
    super.key,
    required this.emoji,
    required this.categoryName,
    required this.transactionCount,
    required this.totalSpent,
    required this.monthOverMonthChange,
    required this.monthlyTrend,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = monthOverMonthChange >= 0;
    final changeColor = isPositive ? AppColors.expense : AppColors.income;
    final changeIcon = isPositive ? Icons.trending_up : Icons.trending_down;
    final changeStr =
        '${isPositive ? '+' : ''}${monthOverMonthChange.toStringAsFixed(0)}% vs last month';
    final barColor = categoryColors[categoryName] ?? AppColors.primary;
    final displayTotal = totalSpent.startsWith('-') ? totalSpent.substring(1) : totalSpent;
    final maxTrend = monthlyTrend.isEmpty
        ? 1.0
        : monthlyTrend.reduce((a, b) => a > b ? a : b);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Emoji icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),

          // Name, count, amount, change
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  categoryName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$transactionCount transactions',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      displayTotal,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(changeIcon, size: 13, color: changeColor),
                    const SizedBox(width: 2),
                    Text(
                      changeStr,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: changeColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Mini bar chart
          SizedBox(
            width: 48,
            height: 40,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxTrend * 1.2,
                barTouchData: BarTouchData(enabled: false),
                titlesData: const FlTitlesData(
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(
                  monthlyTrend.length,
                  (i) => BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: monthlyTrend[i],
                        // Last bar (current month) is full color, others are faded
                        color: i == monthlyTrend.length - 1
                            ? barColor
                            : barColor.withValues(alpha:0.3),
                        width: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: AppColors.textGrey, size: 20),
        ],
      ),
    );
  }
}
import 'package:fintrack_flutter/base_class.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/blue_header_child_cards.dart';
// import 'package:fintrack_flutter/utils/categories/base_model.dart';

// Single source of truth for all category metadata on the frontend
const Map<String, Color> categoryColors = {
  'Food & Dining':              Color(0xFFFF6B6B),
  'Transportation':             Color(0xFFFFB347),
  'Shopping & Retail':          Color(0xFFFF69B4),
  'Others':                     Color(0xFF9CA3AF),
  'Utilities & Services':       Color(0xFF60A5FA),
  'Healthcare & Medical':       Color(0xFF34D399),
  'Entertainment & Recreation': Color(0xFFA78BFA),
  'Income':                     Color(0xFF4ADE80),
  'Charity & Donations':        Color(0xFFFBBF24),
};

// Emoji per category — frontend maps this, backend doesn't need to send it
const Map<String, String> categoryEmojis = {
  'Food & Dining':              '🍔',
  'Transportation':             '🚗',
  'Shopping & Retail':          '🛍️',
  'Others':                     '📦',
  'Utilities & Services':       '💡',
  'Healthcare & Medical':       '💊',
  'Entertainment & Recreation': '🎬',
  'Income':                     '💰',
  'Charity & Donations':        '🤲',
};

// Abbreviations for the legend to prevent truncation
const Map<String, String> categoryAbbreviations = {
  'Food & Dining':              'Food',
  'Transportation':             'Transport',
  'Shopping & Retail':          'Shopping',
  'Others':                     'Others',
  'Utilities & Services':       'Utilities',
  'Healthcare & Medical':       'Healthcare',
  'Entertainment & Recreation': 'Entertainment',
  'Income':                     'Income',
  'Charity & Donations':        'Charity',
};

class CategoryHeaderCard extends StatelessWidget {
  final List<CategorySummary> categories;
  final double totalBudget;

  const CategoryHeaderCard({
    super.key,
    required this.categories,
    required this.totalBudget,
  });

  double get _totalSpent => categories
      .where((c) => c.category!= 'Income')
      .fold(0, (sum, c) => sum + double.parse(c.total).abs());

  @override
  Widget build(BuildContext context) {
    final progress = (_totalSpent / totalBudget).clamp(0.0, 1.0);
    final remaining = totalBudget - _totalSpent;
    final spendingCategories =
        categories.where((c) => c.category != 'Income').toList();

    return BlueHeaderChildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 28,
                    sections: spendingCategories.map((c) {
                      final color = categoryColors[c.category] ?? AppColors.textGrey;
                      return PieChartSectionData(
                        value: double.parse(c.total).abs(),
                        color: color,
                        radius: 16,
                        showTitle: false,
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Spent',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha:0.75),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${_totalSpent.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor: Colors.white.withValues(alpha:0.20),
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(progress * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha:0.75),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${remaining.toStringAsFixed(0)} remaining of \$${totalBudget.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha:0.65),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: spendingCategories.map((c) => _legendItem(c)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(CategorySummary c) {
    final color = categoryColors[c.category];
    final label = categoryAbbreviations[c.category];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label!,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withValues(alpha:0.85),
          ),
        ),
      ],
    );
  }
}
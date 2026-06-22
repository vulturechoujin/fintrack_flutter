import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';

class CategoryRowCard extends StatelessWidget {
  final String emoji;
  final String categoryName;
  final int transactionCount;
  final double totalSpent;
  final double monthOverMonthChange; // e.g. 12.0 = +12%, -8.0 = -8%

  const CategoryRowCard({
    super.key,
    required this.emoji,
    required this.categoryName,
    required this.transactionCount,
    required this.totalSpent,
    required this.monthOverMonthChange,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = monthOverMonthChange >= 0;
    final changeColor = isPositive ? AppColors.expense : AppColors.income;
    final changeIcon = isPositive ? Icons.trending_up : Icons.trending_down;
    final changeStr =
        '${isPositive ? '+' : ''}${monthOverMonthChange.toStringAsFixed(0)}% vs last month';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
                // Category name + transaction count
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
                  // TODO: Replace with actual transaction count from backend
                  '$transactionCount transactions',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    // Total spent
                    Text(
                      // TODO: Replace with actual total spent from backend
                      '\$${totalSpent.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Month-over-month change
                    Icon(changeIcon, size: 13, color: changeColor),
                    const SizedBox(width: 2),
                    Text(
                      // TODO: Replace with actual MoM change from backend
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

          const Icon(Icons.chevron_right, color: AppColors.textGrey, size: 20),
        ],
      ),
    );
  }
}
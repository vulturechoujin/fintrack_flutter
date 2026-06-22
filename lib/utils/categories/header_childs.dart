import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/blue_header_child_cards.dart';

class CategoryHeaderCard extends StatelessWidget {
  final double totalSpent;
  final double totalBudget; // TODO: Replace with real budget from backend

  const CategoryHeaderCard({
    super.key,
    required this.totalSpent,
    required this.totalBudget,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (totalSpent / totalBudget).clamp(0.0, 1.0);
    final remaining = totalBudget - totalSpent;

    return BlueHeaderChildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Text(
            'Total Spent',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.75),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),

          // Amount
          Text(
            // TODO: Replace with actual total spent from backend
            '\$${totalSpent.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.20),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),

          // Remaining budget text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                // TODO: Replace with actual remaining from backend budget
                '\$${remaining.toStringAsFixed(0)} remaining',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.75),
                ),
              ),
              Text(
                'of \$${totalBudget.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.75),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
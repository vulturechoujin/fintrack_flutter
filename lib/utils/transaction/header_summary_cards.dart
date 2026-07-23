import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/blue_header_child_cards.dart';
 
class TransactionSummaryCard extends StatelessWidget {
  final double income;
  final double expenses;
 
  const TransactionSummaryCard({
    super.key,
    required this.income,
    required this.expenses,
  });
 
  @override
  Widget build(BuildContext context) {
    return BlueHeaderChildCard(
      child: Row(
        children: [
          Expanded(
            child: _StatSubCard(
              label: 'Income',
              amount: '\$${income.toStringAsFixed(2)}',
              labelColor: AppColors.income,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatSubCard(
              label: 'Expenses',
              amount: '\$${expenses.toStringAsFixed(2)}',
              labelColor: AppColors.expense,
            ),
          ),
        ],
      ),
    );
  }
}
 
class _StatSubCard extends StatelessWidget {
  final String label;
  final String amount;
  final Color labelColor;
 
  const _StatSubCard({
    required this.label,
    required this.amount,
    required this.labelColor,
  });
 
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha:0.32),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
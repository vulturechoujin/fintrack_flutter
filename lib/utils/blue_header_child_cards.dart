import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';

class BlueHeaderChildCard extends StatelessWidget {
  final String totalBalanceLabel;
  final String totalBalanceAmount;
  final String incomeAmount;
  final String expenseAmount;

  const BlueHeaderChildCard({
    super.key,
    this.totalBalanceLabel = 'Total Balance',
    required this.totalBalanceAmount,
    required this.incomeAmount,
    required this.expenseAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.16),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            totalBalanceLabel,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            totalBalanceAmount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              // Income Column Block
              Expanded(
                child: _buildStatItem(
                  label: 'Income',
                  amount: incomeAmount,
                  amountColor: AppColors.income,
                ),
              ),
              const SizedBox(width: 12),
              // Expense Column Block
              Expanded(
                child: _buildStatItem(
                  label: 'Expenses',
                  amount: expenseAmount,
                  amountColor: AppColors.expense,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String amount,
    required Color amountColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.32),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: amountColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
                ),
              ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
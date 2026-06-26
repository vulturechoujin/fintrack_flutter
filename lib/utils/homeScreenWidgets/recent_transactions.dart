import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/screens/transactions_screen.dart';
import 'package:fintrack_flutter/utils/categories/header_childs.dart';

// TODO: replace mock with GET /transactions/recent?limit=5
// Expected response: [{"merchantName": "...", "category": "...", "amount": 8.50, "isIncome": false}, ...]
const List<Map<String, dynamic>> _mockRecentTransactions = [
  {'merchantName': 'UTown Starbucks', 'category': 'Food & Dining',    'amount': 8.50,   'isIncome': false},
  {'merchantName': 'Part-time Salary','category': 'Income',           'amount': 450.00, 'isIncome': true},
  {'merchantName': 'Central Library', 'category': 'Healthcare & Medical',   'amount': 12.00,  'isIncome': false},
  {'merchantName': 'Techno Edge',     'category': 'Shopping & Retail', 'amount': 45.90,  'isIncome': false},
  {'merchantName': 'Grab',            'category': 'Transportation',   'amount': 14.20,  'isIncome': false},
];

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Transactions',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TransactionsScreen()),
                ),
                child: Text(
                  'See All',
                  style: AppTextStyles.label.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Transaction rows
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppSizes.radiusCard),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: List.generate(_mockRecentTransactions.length, (i) {
                final t = _mockRecentTransactions[i];
                final isLast = i == _mockRecentTransactions.length - 1;
                return _RecentTransactionRow(
                  data: t,
                  showDivider: !isLast,
                );
              }),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _RecentTransactionRow extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool showDivider;

  const _RecentTransactionRow({required this.data, this.showDivider = true});

  @override
  Widget build(BuildContext context) {
    final name = data['merchantName'] as String;
    final category = data['category'] as String;
    final amount = (data['amount'] as num).toDouble();
    final isIncome = data['isIncome'] as bool;

    final emoji = categoryEmojis[category] ?? '📦';
    final amountStr = isIncome
        ? '+\$${amount.toStringAsFixed(2)}'
        : '-\$${amount.toStringAsFixed(2)}';
    final amountColor = isIncome ? AppColors.income : Colors.black87;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Emoji in rounded square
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

              // Name + category
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      category,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),

              // Amount
              Text(
                amountStr,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: amountColor,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            indent: 72,
            endIndent: 16,
            color: AppColors.background,
          ),
      ],
    );
  }
}
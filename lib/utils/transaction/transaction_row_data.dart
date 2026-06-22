import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'base_model.dart';
 
class TransactionRowItem extends StatelessWidget {
  final Transaction transaction;
  final bool showDivider;
 
  const TransactionRowItem({
    super.key,
    required this.transaction,
    this.showDivider = true,
  });
 
  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('h:mm a').format(transaction.dateTime);
    final amountStr = transaction.isIncome
        ? '+\$${transaction.amount.toStringAsFixed(2)}'
        : '\$${transaction.amount.toStringAsFixed(2)}';
    final amountColor = transaction.isIncome
        ? const Color(0xFF22C55E)
        : Colors.black87;
 
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // Emoji icon in rounded square
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    transaction.emoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
              const SizedBox(width: 12),
 
              // Merchant name + time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.merchantName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      timeStr,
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
                  fontSize: 15,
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
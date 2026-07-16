import 'package:fintrack_flutter/base_class.dart';
import 'package:fintrack_flutter/screens/transaction_modal.dart';
import 'package:fintrack_flutter/state_object/transaction_state.dart';
import 'package:fintrack_flutter/utils/categories/header_childs.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:provider/provider.dart';

class TransactionRowItem extends StatelessWidget {
  final Transaction transaction;
  final bool showDivider;
  final VoidCallback? onDelete;
  final VoidCallback? onLongPress;

  const TransactionRowItem({
    super.key,
    required this.transaction,
    this.showDivider = true,
    this.onDelete,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = transaction.transferDate;
    final amountStr = transaction.category == 'Income'
        ? '+\$${transaction.transferAmount}'
        : '\$${transaction.transferAmount}';
    final amountColor = transaction.category == 'Income'
        ? const Color(0xFF22C55E)
        : Colors.black87;
    return Dismissible(
      key: Key(transaction.transactionId!),
      direction: DismissDirection.endToStart, // swipe left only
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.expense,
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 24),
      ),
      confirmDismiss: (_) async {
        // confirmation dialog before deleting
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              'Delete transaction?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            content: Text(
              'Remove "${transaction.merchantDescription}" from your transactions.',
              style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.textGrey),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Delete',
                  style: TextStyle(color: AppColors.expense),
                ),
              ),
            ],
          ),
        );
      },

      onDismissed: (_) async {
        onDelete?.call();
        await context.read<TransactionState>().deleteTransaction(
          transaction.transactionId!,
        );
        await context.read<TransactionState>().refresh();
        // TODO: DELETE /transactions/${transaction.id}
        // On success: refresh TransactionsScreen list + HomepageProvider
      },

      child: GestureDetector(
        onLongPress: onLongPress,
        child: Column(
          children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      categoryEmojis[transaction.category]!,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.merchantDescription,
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
      ),
    ));
  }
}

import 'package:fintrack_flutter/base_class.dart';
import 'package:fintrack_flutter/screens/transaction_modal.dart';
import 'package:fintrack_flutter/state_object/transaction_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'transaction_row_data.dart';

class TransactionGroupCard extends StatelessWidget {
  final String dateLabel; // e.g. "Today", "Yesterday", "Mon, 12 May"
  final List<Transaction> transactions;

  const TransactionGroupCard({
    super.key,
    required this.dateLabel,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date label sits above the card, not inside it
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            dateLabel,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),

        // White card containing all rows for this date
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              children: [
                for (int i = 0; i < transactions.length; i++)
                  TransactionRowItem(
                    transaction: transactions[i],
                    showDivider: i < transactions.length - 1,
                    onDelete: () async {
                      // TODO: bubble up to TransactionsScreen to remove from _allTransactions
                      // For now just prints
                      transactions.removeAt(i);
                      await context.read<TransactionState>().deleteTransaction(
                        transactions[i].transactionId!,
                      );
                      await context.read<TransactionState>().refresh();
                      debugPrint(
                        'Deleted: ${transactions[i].merchantDescription}',
                      );
                    },
                    onLongPress: () {
                      showGeneralDialog(
                        context: context,
                        barrierDismissible: true,
                        barrierLabel: 'Edit Transaction',
                        barrierColor: Colors.black.withValues(alpha: 0.3),
                        pageBuilder: (_, __, ___) => TransactionModal(
                          currentTransaction: transactions[i],
                          onTransactionUpdate: (transaction) async {
                            await context
                                .read<TransactionState>()
                                .updateTransaction(transaction);
                          },
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

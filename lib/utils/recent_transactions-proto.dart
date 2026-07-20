import 'package:fintrack_flutter/screens/transactions_screen.dart';
import 'package:fintrack_flutter/state_object/transaction_state.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/transaction_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Transaction',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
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
          SizedBox(height: 12),
          Consumer<TransactionState>(
            builder: (context, provider, child) {
              return provider.isLoading
                  ? CircularProgressIndicator()
                  : provider.transaction.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text(
                          'No transactions yet - Parse your pdf or create one.',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: provider.transaction.length,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      separatorBuilder: (BuildContext context, int index) {
                        bool showDivider = index != provider.transaction.length;
                        return Column(
                          children: [
                            if (showDivider)
                              const Divider(
                                height: 1,
                                indent: 72,
                                endIndent: 16,
                                color: AppColors.background,
                              ),
                            SizedBox(height: 12),
                          ],
                        );
                      },
                      itemBuilder: (context, index) {
                        final transaction = provider.transaction[index];
                        return TransactionCard(
                          merchantName: transaction.merchantDescription,
                          category: transaction.category,
                          dateTime: transaction.transferDate,
                          amount: transaction.transferAmount.toStringAsFixed(2),
                        );
                      },
                    );
            },
          ),
        ],
      ),
    );
  }
}

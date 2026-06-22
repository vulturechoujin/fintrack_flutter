import 'package:fintrack_flutter/global_state.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/transaction_card.dart';
import 'package:fintrack_flutter/screens/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TransactionsScreen()),
                  );
                },
                child: const Text(
                  'Recent Transaction',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
              Text(
                  'See All',
                  style: AppTextStyles.label.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Consumer<HomepageProvider>(
            builder: (context, provider, child) {
              return provider.isLoading
                  ? CircularProgressIndicator()
                  : ListView.builder(
                      itemCount: provider.transaction.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final transaction = provider.transaction[index];
                        return TransactionCard(
                          merchantName: transaction.merchantName,
                          category: transaction.transferType,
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


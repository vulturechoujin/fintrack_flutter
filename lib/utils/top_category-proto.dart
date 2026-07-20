import 'package:fintrack_flutter/state_object/transaction_state.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/categories/header_childs.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TopCategory extends StatefulWidget {
  const TopCategory({super.key});

  @override
  State<TopCategory> createState() => _TopCategoryState();
}

class _TopCategoryState extends State<TopCategory> {
  final selectedMonth = DateTime(DateTime.now().year,DateTime.now().month);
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
                'Top Categories',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Consumer<TransactionState>(
            builder: (context, provider, child) {
              if(provider.transactionGroup[selectedMonth] == null){
                provider.loadTransactionInGroup(selectedMonth);
              }
              return provider.isLoading
                  ? const CircularProgressIndicator()
                  : Consumer<TransactionState>(
                      builder: (context, provider, child) {
                        return provider.isLoading
                            ? const CircularProgressIndicator()
                            : provider.transactionGroup[selectedMonth]!.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.only(top: 40),
                                child: Center(
                                  child: Text(
                                    'No transactions yet - Parse your pdf or create one.',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              )
                            : Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: provider.transactionGroup[selectedMonth]!.map((
                                  transactionSummary,
                                ) {
                                  return _buildCategoryCard(
                                    categoryType: transactionSummary.category,
                                    totalAmount: transactionSummary.total,
                                  );
                                }).toList(),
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

Widget _buildCategoryCard({
  required String categoryType,
  required String totalAmount,
}) {
  final currentCategoryColor =
      categoryColors[categoryType] ?? AppColors.primary;
  return Container(
    width: 170,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppSizes.radiusCard),
      boxShadow: const [
        BoxShadow(
          color: Color(0x19000000),
          blurRadius: 2,
          offset: Offset(0, 1),
          spreadRadius: -1,
        ),
        BoxShadow(
          color: Color(0x19000000),
          blurRadius: 3,
          offset: Offset(0, 1),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: currentCategoryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              alignment: Alignment.center,
              child: Text(categoryEmojis[categoryType]!),
            ),
            const Icon(Icons.trending_up, size: 16, color: AppColors.textGrey),
          ],
        ),

        const SizedBox(height: 12),

        Text(categoryType, style: AppTextStyles.subtitle),

        const SizedBox(height: 4),

        Text(totalAmount, style: AppTextStyles.expense),
      ],
    ),
  );
}

import 'package:fintrack_flutter/global_state.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TopCategory extends StatefulWidget {
  const TopCategory({super.key});

  @override
  State<TopCategory> createState() => _TopCategoryState();
}

class _TopCategoryState extends State<TopCategory> {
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
              const Text(
                'Top Categories',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Consumer<HomepageProvider>(
            builder: (context, provider, child) {
              return provider.isLoading
                  ? const CircularProgressIndicator()
                  : Consumer<HomepageProvider>(
                      builder: (context, provider, child) {
                        return provider.isLoading
                            ? const CircularProgressIndicator()
                            : Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: provider.transactionGroup.map((
                                  transactionSummary,
                                ) {
                                  return _buildCategoryCard(
                                    cardIcon: Icon(Icons.food_bank),
                                    categoryType: "FOOD_AND_DRINK",
                                    totalAmount: transactionSummary
                                        .totalTransferAmount
                                        .toString(),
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
  required Widget cardIcon,
  required String categoryType,
  required String totalAmount,
}) {
  return Container(
    width: 153,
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
                color: const Color(0x1F155DFC),
                borderRadius: BorderRadius.circular(999),
              ),
              alignment: Alignment.center,
              child: cardIcon,
            ),
            const Icon(Icons.more_horiz, color: Colors.grey, size: 18),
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

import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
import 'package:fintrack_flutter/utils/blue_header_child_cards.dart';
import 'package:fintrack_flutter/utils/white_content_card.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      title: 'Categories',
      onBackPress: () => Navigator.maybePop(context),
      
      // Kept the glass layout tracking container for your overview context
      headerSummaryCard: const BlueHeaderChildCard(
        totalBalanceLabel: 'Category Spending',
        totalBalanceAmount: r'$0.00',
        incomeAmount: r'$0.00',
        expenseAmount: r'$0.00',
      ),
      
      bodyChildren: [
        // Card 1: Main Categories Container (Completely Empty)
        WhiteContentCard(
          title: 'Category Breakdown',
          trailing: IconButton(
            icon: const Icon(Icons.add, size: 20, color: AppColors.primary),
            onPressed: () {
              // Action to handle adding custom categories later
            },
          ),
          child: const SizedBox(
            height: 180,
            child: Center(
              child: Text(
                'Category contents coming soon',
                style: TextStyle(color: AppColors.textGrey, fontSize: 13),
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Card 2: Secondary Insights/Metrics Container (Completely Empty)
        const WhiteContentCard(
          title: 'Category Metrics',
          child: SizedBox(
            height: 120,
            child: Center(
              child: Text(
                'Metrics coming soon',
                style: TextStyle(color: AppColors.textGrey, fontSize: 13),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
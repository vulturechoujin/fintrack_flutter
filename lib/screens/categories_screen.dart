import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
import 'package:fintrack_flutter/utils/blue_header_child_cards.dart';
import 'package:fintrack_flutter/utils/category_row_cards.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      title: 'Categories',
      onBackPress: () => Navigator.maybePop(context),
      
      // Kept the glass layout tracking container for your overview context
      headerSummaryCard: const BlueHeaderChildCard(
        child: SizedBox(height: 80),
      ),
      
      bodyChildren: [
        const CategoryRowCard(
          emoji: '🍔',
          categoryName: 'Food & Drinks',
          transactionCount: 0, // TODO: wire from backend
          totalSpent: 115.00,  // TODO: wire from CategorySummary.amount
        ),
        
        const SizedBox(height: 12),
        const CategoryRowCard(
          emoji: '🚗',
          categoryName: 'Transport',
          transactionCount: 0,
          totalSpent: 115.00,
        ),

        const SizedBox(height: 12),
        
        const CategoryRowCard(
          emoji: '🎬',
          categoryName: 'Entertainment',
          transactionCount: 0,
          totalSpent: 115.00,
        ),
      ],
    );
  }
}

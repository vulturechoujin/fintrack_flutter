import 'package:flutter/material.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
import 'package:fintrack_flutter/utils/categories/category_row_cards.dart';
import 'package:fintrack_flutter/utils/categories/base_model.dart';
import 'package:fintrack_flutter/utils/categories/header_childs.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  // TODO: Replace with GET /categories/summary?month=YYYY-MM
  // Response shape: list of { emoji, categoryName, transactionCount, totalSpent, monthOverMonthChange }
  static const List<CategoryData> _categories = [
    CategoryData(
      emoji: '🍔',
      categoryName: 'Food & Dining',
      transactionCount: 18,
      totalSpent: 342.00,
      monthOverMonthChange: 12.0,
    ),
    CategoryData(
      emoji: '🚗',
      categoryName: 'Transport',
      transactionCount: 11,
      totalSpent: 198.00,
      monthOverMonthChange: -8.0,
    ),
    CategoryData(
      emoji: '🛍️',
      categoryName: 'Shopping',
      transactionCount: 7,
      totalSpent: 156.00,
      monthOverMonthChange: 5.0,
    ),
    CategoryData(
      emoji: '📚',
      categoryName: 'Education',
      transactionCount: 4,
      totalSpent: 79.00,
      monthOverMonthChange: -20.0,
    ),
    CategoryData(
      emoji: '💊',
      categoryName: 'Health',
      transactionCount: 3,
      totalSpent: 52.00,
      monthOverMonthChange: 0.0,
    ),
    CategoryData(
      emoji: '🎬',
      categoryName: 'Entertainment',
      transactionCount: 5,
      totalSpent: 107.00,
      monthOverMonthChange: 3.0,
    ),
  ];

  // Derived from category list — no hardcoding needed
  double get _totalSpent =>
      _categories.fold(0, (sum, c) => sum + c.totalSpent);

  // TODO: Replace with real budget from backend GET /budget?month=YYYY-MM
  static const double _totalBudget = 1220.00;

  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      title: 'Categories',
      onBackPress: () => Navigator.maybePop(context),
      headerSummaryCard: CategoryHeaderCard(
        totalSpent: _totalSpent,
        totalBudget: _totalBudget,
      ),
      bodyChildren: [
        for (int i = 0; i < _categories.length; i++) ...[
          CategoryRowCard(
            emoji: _categories[i].emoji,
            categoryName: _categories[i].categoryName,
            transactionCount: _categories[i].transactionCount,
            totalSpent: _categories[i].totalSpent,
            monthOverMonthChange: _categories[i].monthOverMonthChange,
          ),
          if (i < _categories.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}
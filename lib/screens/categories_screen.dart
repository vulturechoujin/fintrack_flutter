import 'package:fintrack_flutter/state_object/transaction_state.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
import 'package:fintrack_flutter/utils/categories/category_row_cards.dart';
import 'package:fintrack_flutter/utils/categories/header_childs.dart';
import 'package:provider/provider.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  
  // TODO: Replace with GET /categories/summary?month=YYYY-MM
  // Backend returns: categoryName, transactionCount, totalSpent,
  //                  monthOverMonthChange, monthlyTrend
  // Frontend maps emoji and color from categoryEmojis and categoryColors
  // static const List<CategoryData> _categories = [
  //   CategoryData(categoryName: 'Food & Dining',              transactionCount: 18, totalSpent: 342.00, monthOverMonthChange: 12.0,  monthlyTrend: [280, 310, 305, 342]),
  //   CategoryData(categoryName: 'Transportation',             transactionCount: 11, totalSpent: 198.00, monthOverMonthChange: -8.0,  monthlyTrend: [210, 225, 215, 198]),
  //   CategoryData(categoryName: 'Shopping & Retail',          transactionCount: 7,  totalSpent: 156.00, monthOverMonthChange: 5.0,   monthlyTrend: [120, 140, 148, 156]),
  //   CategoryData(categoryName: 'Others',                     transactionCount: 4,  totalSpent: 63.00,  monthOverMonthChange: 0.0,   monthlyTrend: [60, 55, 63, 63]),
  //   CategoryData(categoryName: 'Utilities & Services',       transactionCount: 5,  totalSpent: 89.00,  monthOverMonthChange: -3.0,  monthlyTrend: [95, 92, 92, 89]),
  //   CategoryData(categoryName: 'Healthcare & Medical',       transactionCount: 3,  totalSpent: 52.00,  monthOverMonthChange: 0.0,   monthlyTrend: [50, 48, 52, 52]),
  //   CategoryData(categoryName: 'Entertainment & Recreation', transactionCount: 6,  totalSpent: 107.00, monthOverMonthChange: 3.0,   monthlyTrend: [90, 98, 104, 107]),
  //   CategoryData(categoryName: 'Income',                     transactionCount: 2,  totalSpent: 0.00,   monthOverMonthChange: 0.0,   monthlyTrend: [0, 0, 0, 0]),
  //   CategoryData(categoryName: 'Charity & Donations',        transactionCount: 1,  totalSpent: 30.00,  monthOverMonthChange: 0.0,   monthlyTrend: [30, 30, 30, 30]),
  // ];

  // TODO: Replace with GET /budget?month=YYYY-MM
  static const double _totalBudget = 1220.00;

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
  }

  void _nextMonth() {
    if (!_isCurrentMonth) {
      setState(() {
        _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
      });
    }
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _selectedMonth.year == now.year && _selectedMonth.month == now.month;
  }

  String get _monthLabel {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[_selectedMonth.month - 1]} ${_selectedMonth.year}';
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      title: 'Categories',
      onBackPress: () => Navigator.maybePop(context),
      headerSummaryCard: Consumer<TransactionState>(builder: (context,provider,child){
        return CategoryHeaderCard(
        categories: provider.transactionGroup,
        totalBudget: _totalBudget,
      );
      }),
      bodyChildren: [
        // Month navigator
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: _previousMonth,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.chevron_left, size: 20, color: AppColors.primary),
              ),
            ),
            Text(
              _monthLabel,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            GestureDetector(
              onTap: _nextMonth,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: _isCurrentMonth ? AppColors.textGrey : AppColors.primary,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),
        Consumer<TransactionState>(builder:(context,provider,child){
          return provider.isLoading?CircularProgressIndicator():
                  ListView.separated(
                      itemCount: provider.transaction.length,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      separatorBuilder: (BuildContext context, int index) => const SizedBox(height:12,),
                      itemBuilder: (context, index) {
                        final currentCategory = provider.transactionGroup[index];
                        return       CategoryRowCard(
                              emoji: categoryEmojis[currentCategory.category] ?? '📦',
                              categoryName: currentCategory.category,
                              transactionCount: currentCategory.numTransactions,
                              totalSpent: currentCategory.total.toStringAsFixed(2),
                                monthOverMonthChange: 0.05,
                                monthlyTrend: [100.00, 100.00,100.00,100.00],
                              );
                        },
                      );
          }),
          // Category rows — emoji derived from categoryEmojis map
        ],
      );
    }
  }
  List<Widget> _buildCategoryWidgets(dynamic _categories) {
    return [
      for (int i = 0; i < _categories.length; i++) ...[
        CategoryRowCard(
        emoji: categoryEmojis[_categories[i].categoryName] ?? '📦',
        categoryName: _categories[i].categoryName,
        transactionCount: _categories[i].transactionCount,
        totalSpent: _categories[i].totalSpent,
        monthOverMonthChange: _categories[i].monthOverMonthChange,
        monthlyTrend: _categories[i].monthlyTrend,
      ),
      if (i < _categories.length - 1)
        const SizedBox(height: 12),
    ],
  ];
}
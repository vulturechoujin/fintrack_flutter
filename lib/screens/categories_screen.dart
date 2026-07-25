import 'package:fintrack_flutter/state_object/cash_state.dart';
import 'package:fintrack_flutter/state_object/transaction_state.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
import 'package:fintrack_flutter/utils/categories/category_row_cards.dart';
import 'package:fintrack_flutter/utils/categories/header_childs.dart';
import 'package:provider/provider.dart';
//Categories screen displays the list of categories with their respective transaction counts, total spent, and month-over-month changes. 
//It also allows users to navigate between months to view category data for different time periods.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  //get previous month
  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
  }
  //get next month, but only if it's not the current month
  void _nextMonth() {
    if (!_isCurrentMonth) {
      setState(() {
        _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
      });
    }
  }
  //check if the selected month is the current month
  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _selectedMonth.year == now.year && _selectedMonth.month == now.month;
  }
  //get the label for the selected month in the format "Month Year"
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
      currentTabIndex: 2, // NEW: Show bottom nav bar with "Categories" selected
      headerSummaryCard: Consumer2<TransactionState,CashState>(builder: (context,transactionProvider,cashProvider,child){
        return CategoryHeaderCard(
        categories: transactionProvider.transactionGroupMonthly[_selectedMonth]??[],
        totalBudget: cashProvider.balance,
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
                      color: Colors.black.withValues(alpha:0.05),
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
            // Next month button is disabled if it's the current month
            GestureDetector(
              onTap: _isCurrentMonth ? null : _nextMonth,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha:0.05),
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
        //Category rows — emoji derived from categoryEmojis map
        Consumer<TransactionState>(builder:(context,provider,child){
          if(provider.transactionGroupMonthly[_selectedMonth] == null){
            provider.loadTransactionInGroupMonthly(_selectedMonth);
          }
          if(provider.groupTransactionCategoryWeekly[_selectedMonth] == null){
            provider.loadTransactionMonthly(_selectedMonth);
          }
          //TODO: Change the text to either indicates transaction loading or clearly no transaction
          final monthlyLoaded = provider.transactionGroupMonthly[_selectedMonth] != null;
          final weeklyLoaded = provider.groupTransactionCategoryWeekly[_selectedMonth] != null;
          return (!monthlyLoaded || !weeklyLoaded)?CircularProgressIndicator():
                  (provider.transactionGroupMonthly[_selectedMonth]!.isEmpty)?Text(
                                    'No transactions yet - Parse your pdf or create one.',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    )
                  ):
                  ListView.separated(
                      itemCount: provider.transactionGroupMonthly[_selectedMonth]!.length,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      separatorBuilder: (BuildContext context, int index) => const SizedBox(height:12,),
                      itemBuilder: (context, index) {
                        final currentCategory = provider.transactionGroupMonthly[_selectedMonth]![index];
                        return       CategoryRowCard(
                              emoji: categoryEmojis[currentCategory.category] ?? '📦',
                              categoryName: currentCategory.category,
                              transactionCount: (currentCategory.numTransactions),
                              totalSpent: currentCategory.total,
                              monthOverMonthChange: double.parse(currentCategory.monthOverMonthChange),
                              monthlyTrend:provider.groupTransactionCategoryWeekly[_selectedMonth]![currentCategory.category]??[0.0,0.0,0.0,0.0],
                              );
                        },
                      );
          }),
          // Category rows — emoji derived from categoryEmojis map
        ],
      );
    }
  }
  // Helper function to build a list of CategoryRowCard widgets from the categories data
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
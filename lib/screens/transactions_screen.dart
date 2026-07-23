import 'package:fintrack_flutter/base_class.dart';
import 'package:fintrack_flutter/state_object/transaction_state.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
import 'package:fintrack_flutter/utils/transaction/header_summary_cards.dart';
import 'package:fintrack_flutter/utils/transaction/transaction_group_row.dart';
import 'package:provider/provider.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  List<Transaction> getMonthTransactions(
    List<Transaction> allTransactions,
    DateTime selectedMonth,
  ) {
    return allTransactions.where((t) {
      return DateTime.parse(t.transferDate).year == selectedMonth.year &&
          DateTime.parse(t.transferDate).month == selectedMonth.month;
    }).toList();
  }


    // Group by date, sorted most recent first
  Map<String, List<Transaction>> getGroupedTransactions(
    List<Transaction> allTransactions,
    DateTime selectedMonth
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final Map<String, List<Transaction>> groups = {};
    final List<Transaction> monthTransactions = getMonthTransactions(allTransactions,selectedMonth);
    for (final t in monthTransactions) {
      final date = DateTime(
        DateTime.parse(t.transferDate).year,
        DateTime.parse(t.transferDate).month,
        DateTime.parse(t.transferDate).day,
      );

      final String label;

      if (date == today) {
        label = 'Today';
      } else if (date == yesterday) {
        label = 'Yesterday';
      } else {
        label = '${_weekday(date.weekday)}, ${_month(date.month)} ${date.day}';
      }

      groups.putIfAbsent(label, () => []).add(t);
    }

    return groups;
  }

  double getTotalIncome(List<Transaction> monthTransactions) {
    return monthTransactions
        .where((t) => t.category == 'Income')
        .fold(0.0, (sum, t) => sum + (t.transferAmount));
  }

  double getTotalExpenses(List<Transaction> monthTransactions) {
    return monthTransactions
        .where((t) => t.category != 'Income')
        .fold(0.0, (sum, t) => sum + (t.transferAmount));
  }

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

  String get _monthLabel {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[_selectedMonth.month - 1]} ${_selectedMonth.year}';
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _selectedMonth.year == now.year && _selectedMonth.month == now.month;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionState>(builder: (context,provider,child){
      final groups = getGroupedTransactions(provider.transactionDisplay,_selectedMonth);
      return BaseScreenLayout(
      title: 'Transactions',
      onBackPress: () => Navigator.maybePop(context),
      currentTabIndex: 1, // NEW: Show bottom nav bar with "Transactions" selected
      headerSummaryCard: TransactionSummaryCard(
        income: getTotalIncome(provider.transactionDisplay),
        expenses: getTotalExpenses(provider.transactionDisplay),
      ),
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
                      color: Colors.black.withValues(alpha: 0.05),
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

        const SizedBox(height: 20),

        // Date-grouped transaction cards
        if (groups.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Text(
                'No transactions this month',
                style: TextStyle(fontSize: 14, color: AppColors.textGrey),
              ),
            ),
          )
        else
          for (final entry in groups.entries) ...[
            TransactionGroupCard(
              dateLabel: entry.key,
              transactions: entry.value,
            ),
            const SizedBox(height: 16),
          ],
      ],
    );});
  }

  String _weekday(int d) =>
      ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d - 1];

  String _month(int m) =>
      ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
       'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][m - 1];
}


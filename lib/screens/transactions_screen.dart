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

  // // TODO: Replace with GET /transactions?month=YYYY-MM
  // final List<Transaction> _allTransactions = [
  //   // ── June 2026 ────────────────────────────────────────────────────────────
  //   Transaction(id: 'j1', merchantName: 'UTown Starbucks', category: 'Food', emoji: '☕', dateTime: DateTime(2026, 6, 22, 8, 15), amount: 8.50, isIncome: false),
  //   Transaction(id: 'j2', merchantName: 'Grab Ride', category: 'Transport', emoji: '🚗', dateTime: DateTime(2026, 6, 22, 9, 30), amount: 12.40, isIncome: false),
  //   Transaction(id: 'j3', merchantName: 'Part-time Salary', category: 'Income', emoji: '💼', dateTime: DateTime(2026, 6, 21, 9, 0), amount: 450.00, isIncome: true),
  //   Transaction(id: 'j4', merchantName: 'Fairprice', category: 'Groceries', emoji: '🛒', dateTime: DateTime(2026, 6, 21, 14, 20), amount: 34.60, isIncome: false),
  //   Transaction(id: 'j5', merchantName: 'Netflix', category: 'Entertainment', emoji: '🎬', dateTime: DateTime(2026, 6, 20, 10, 0), amount: 15.98, isIncome: false),
  //   Transaction(id: 'j6', merchantName: 'Techno Edge Canteen', category: 'Food', emoji: '🍜', dateTime: DateTime(2026, 6, 20, 12, 45), amount: 5.50, isIncome: false),
  //   Transaction(id: 'j7', merchantName: 'Bus Card Top-up', category: 'Transport', emoji: '🚌', dateTime: DateTime(2026, 6, 19, 8, 0), amount: 20.00, isIncome: false),
  //   Transaction(id: 'j8', merchantName: 'Shopee', category: 'Shopping', emoji: '🛍️', dateTime: DateTime(2026, 6, 19, 15, 30), amount: 67.90, isIncome: false),
  //   Transaction(id: 'j9', merchantName: 'Freelance Payment', category: 'Income', emoji: '💻', dateTime: DateTime(2026, 6, 18, 11, 0), amount: 320.00, isIncome: true),
  //   Transaction(id: 'j10', merchantName: 'Central Library Fine', category: 'Education', emoji: '📚', dateTime: DateTime(2026, 6, 18, 16, 0), amount: 3.00, isIncome: false),
  //   Transaction(id: 'j11', merchantName: 'PGP Canteen', category: 'Food', emoji: '🍱', dateTime: DateTime(2026, 6, 17, 12, 30), amount: 4.80, isIncome: false),
  //   Transaction(id: 'j12', merchantName: 'Spotify', category: 'Entertainment', emoji: '🎵', dateTime: DateTime(2026, 6, 17, 10, 0), amount: 9.99, isIncome: false),
  //   Transaction(id: 'j13', merchantName: 'Watsons', category: 'Health', emoji: '💊', dateTime: DateTime(2026, 6, 16, 13, 0), amount: 22.50, isIncome: false),
  //   Transaction(id: 'j14', merchantName: 'Grab Food', category: 'Food', emoji: '🍔', dateTime: DateTime(2026, 6, 16, 19, 45), amount: 18.70, isIncome: false),
  //   Transaction(id: 'j15', merchantName: 'NUS Bursary', category: 'Income', emoji: '🎓', dateTime: DateTime(2026, 6, 15, 9, 0), amount: 500.00, isIncome: true),
  //   Transaction(id: 'j16', merchantName: 'Uniqlo', category: 'Shopping', emoji: '👕', dateTime: DateTime(2026, 6, 14, 14, 0), amount: 49.90, isIncome: false),
  //   Transaction(id: 'j17', merchantName: 'MRT Top-up', category: 'Transport', emoji: '🚇', dateTime: DateTime(2026, 6, 13, 8, 30), amount: 20.00, isIncome: false),
  //   Transaction(id: 'j18', merchantName: 'The Deck Canteen', category: 'Food', emoji: '🍛', dateTime: DateTime(2026, 6, 13, 12, 0), amount: 4.50, isIncome: false),
 
  //   // ── May 2026 ─────────────────────────────────────────────────────────────
  //   Transaction(id: 'm1', merchantName: 'Part-time Salary', category: 'Income', emoji: '💼', dateTime: DateTime(2026, 5, 31, 9, 0), amount: 450.00, isIncome: true),
  //   Transaction(id: 'm2', merchantName: 'Grab Ride', category: 'Transport', emoji: '🚗', dateTime: DateTime(2026, 5, 30, 18, 0), amount: 14.20, isIncome: false),
  //   Transaction(id: 'm3', merchantName: 'UTown Starbucks', category: 'Food', emoji: '☕', dateTime: DateTime(2026, 5, 30, 9, 0), amount: 8.50, isIncome: false),
  //   Transaction(id: 'm4', merchantName: 'Shopee', category: 'Shopping', emoji: '🛍️', dateTime: DateTime(2026, 5, 28, 20, 0), amount: 112.40, isIncome: false),
  //   Transaction(id: 'm5', merchantName: 'Fairprice', category: 'Groceries', emoji: '🛒', dateTime: DateTime(2026, 5, 27, 11, 30), amount: 41.20, isIncome: false),
  //   Transaction(id: 'm6', merchantName: 'Netflix', category: 'Entertainment', emoji: '🎬', dateTime: DateTime(2026, 5, 25, 10, 0), amount: 15.98, isIncome: false),
  //   Transaction(id: 'm7', merchantName: 'Freelance Payment', category: 'Income', emoji: '💻', dateTime: DateTime(2026, 5, 22, 14, 0), amount: 280.00, isIncome: true),
  //   Transaction(id: 'm8', merchantName: 'Bus Card Top-up', category: 'Transport', emoji: '🚌', dateTime: DateTime(2026, 5, 20, 8, 0), amount: 20.00, isIncome: false),
  //   Transaction(id: 'm9', merchantName: 'Watsons', category: 'Health', emoji: '💊', dateTime: DateTime(2026, 5, 18, 13, 0), amount: 18.90, isIncome: false),
  //   Transaction(id: 'm10', merchantName: 'PGP Canteen', category: 'Food', emoji: '🍱', dateTime: DateTime(2026, 5, 17, 12, 0), amount: 4.80, isIncome: false),
  //   Transaction(id: 'm11', merchantName: 'Spotify', category: 'Entertainment', emoji: '🎵', dateTime: DateTime(2026, 5, 15, 10, 0), amount: 9.99, isIncome: false),
  //   Transaction(id: 'm12', merchantName: 'Grab Food', category: 'Food', emoji: '🍔', dateTime: DateTime(2026, 5, 14, 19, 0), amount: 22.30, isIncome: false),
  //   Transaction(id: 'm13', merchantName: 'Uniqlo', category: 'Shopping', emoji: '👕', dateTime: DateTime(2026, 5, 12, 15, 0), amount: 79.90, isIncome: false),
  //   Transaction(id: 'm14', merchantName: 'MRT Top-up', category: 'Transport', emoji: '🚇', dateTime: DateTime(2026, 5, 10, 8, 0), amount: 20.00, isIncome: false),
  //   Transaction(id: 'm15', merchantName: 'The Deck Canteen', category: 'Food', emoji: '🍛', dateTime: DateTime(2026, 5, 8, 12, 30), amount: 4.50, isIncome: false),
  //   Transaction(id: 'm16', merchantName: 'NUS Bursary', category: 'Income', emoji: '🎓', dateTime: DateTime(2026, 5, 5, 9, 0), amount: 500.00, isIncome: true),
  //   Transaction(id: 'm17', merchantName: 'Techno Edge Canteen', category: 'Food', emoji: '🍜', dateTime: DateTime(2026, 5, 3, 12, 0), amount: 5.50, isIncome: false),
  //   Transaction(id: 'm18', merchantName: 'Central Library Fine', category: 'Education', emoji: '📚', dateTime: DateTime(2026, 5, 2, 16, 0), amount: 2.00, isIncome: false),
 
  //   // ── April 2026 ───────────────────────────────────────────────────────────
  //   Transaction(id: 'a1', merchantName: 'Part-time Salary', category: 'Income', emoji: '💼', dateTime: DateTime(2026, 4, 30, 9, 0), amount: 450.00, isIncome: true),
  //   Transaction(id: 'a2', merchantName: 'Shopee', category: 'Shopping', emoji: '🛍️', dateTime: DateTime(2026, 4, 28, 20, 0), amount: 95.60, isIncome: false),
  //   Transaction(id: 'a3', merchantName: 'Grab Ride', category: 'Transport', emoji: '🚗', dateTime: DateTime(2026, 4, 27, 18, 30), amount: 11.80, isIncome: false),
  //   Transaction(id: 'a4', merchantName: 'Fairprice', category: 'Groceries', emoji: '🛒', dateTime: DateTime(2026, 4, 25, 11, 0), amount: 38.40, isIncome: false),
  //   Transaction(id: 'a5', merchantName: 'Netflix', category: 'Entertainment', emoji: '🎬', dateTime: DateTime(2026, 4, 25, 10, 0), amount: 15.98, isIncome: false),
  //   Transaction(id: 'a6', merchantName: 'Freelance Payment', category: 'Income', emoji: '💻', dateTime: DateTime(2026, 4, 22, 14, 0), amount: 150.00, isIncome: true),
  //   Transaction(id: 'a7', merchantName: 'Watsons', category: 'Health', emoji: '💊', dateTime: DateTime(2026, 4, 20, 13, 0), amount: 31.20, isIncome: false),
  //   Transaction(id: 'a8', merchantName: 'Bus Card Top-up', category: 'Transport', emoji: '🚌', dateTime: DateTime(2026, 4, 18, 8, 0), amount: 20.00, isIncome: false),
  //   Transaction(id: 'a9', merchantName: 'Spotify', category: 'Entertainment', emoji: '🎵', dateTime: DateTime(2026, 4, 15, 10, 0), amount: 9.99, isIncome: false),
  //   Transaction(id: 'a10', merchantName: 'Grab Food', category: 'Food', emoji: '🍔', dateTime: DateTime(2026, 4, 14, 19, 30), amount: 19.80, isIncome: false),
  //   Transaction(id: 'a11', merchantName: 'UTown Starbucks', category: 'Food', emoji: '☕', dateTime: DateTime(2026, 4, 12, 9, 0), amount: 8.50, isIncome: false),
  //   Transaction(id: 'a12', merchantName: 'MRT Top-up', category: 'Transport', emoji: '🚇', dateTime: DateTime(2026, 4, 10, 8, 0), amount: 20.00, isIncome: false),
  //   Transaction(id: 'a13', merchantName: 'NUS Bursary', category: 'Income', emoji: '🎓', dateTime: DateTime(2026, 4, 5, 9, 0), amount: 500.00, isIncome: true),
  //   Transaction(id: 'a14', merchantName: 'The Deck Canteen', category: 'Food', emoji: '🍛', dateTime: DateTime(2026, 4, 4, 12, 0), amount: 4.50, isIncome: false),
  //   Transaction(id: 'a15', merchantName: 'Techno Edge Canteen', category: 'Food', emoji: '🍜', dateTime: DateTime(2026, 4, 3, 12, 30), amount: 5.50, isIncome: false),
  //   Transaction(id: 'a16', merchantName: 'Uniqlo', category: 'Shopping', emoji: '👕', dateTime: DateTime(2026, 4, 2, 14, 0), amount: 59.90, isIncome: false),
  //   Transaction(id: 'a17', merchantName: 'PGP Canteen', category: 'Food', emoji: '🍱', dateTime: DateTime(2026, 4, 1, 12, 0), amount: 4.80, isIncome: false),
  // ];
  // Transactions filtered to the selected month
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
    DateTime selected_month
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final Map<String, List<Transaction>> groups = {};
    final List<Transaction> monthTransactions = getMonthTransactions(allTransactions,selected_month);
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


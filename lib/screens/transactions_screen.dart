import 'package:flutter/material.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
import 'package:fintrack_flutter/utils/transaction/header_summary_cards.dart';
 
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});
 
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}
 
class _TransactionsScreenState extends State<TransactionsScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
 
  // TODO: Replace with real values from GET /transactions/summary?month=YYYY-MM
  final double _income = 630.00;
  final double _expenses = 193.28;
 
  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      title: 'Transactions',
      onBackPress: () => Navigator.maybePop(context),
      headerSummaryCard: TransactionSummaryCard(
        income: _income,
        expenses: _expenses,
      ),
      bodyChildren: const [],
    );
  }
}
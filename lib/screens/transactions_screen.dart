import 'package:flutter/material.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
 
class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});
 
  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      title: 'Transactions',
      onBackPress: () => Navigator.maybePop(context),
      headerSummaryCard: Container(), // TODO: TransactionSummaryCard
      bodyChildren: const [], // TODO: search bar, filter chips, transaction groups
    );
  }
}
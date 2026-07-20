import 'package:fintrack_flutter/base_class.dart';
import 'package:flutter/material.dart';

class AnalysisState extends ChangeNotifier {
  bool isLoading = false;
  List<Transaction> monthlyTransaction = [];
  Map<String, List<double>> groupTransactionCategoryWeekly = {};
  Future<void> init() async {
    try {
      isLoading = true;
      notifyListeners();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    notifyListeners();
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:fintrack_flutter/base_class.dart';
import 'package:fintrack_flutter/date_filter.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:flutter/material.dart';

Future<dynamic> getPayload() async {
  var response = await BaseClient().get('/v1/payload').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  return response;
}

Map<String, List<dynamic>> filterTransactionInCategory(List<dynamic> data) {
  Map<String, List<dynamic>> groupByCategory = <String, List<Transaction>>{};
  for (var transactionInJson in data) {
    Transaction transaction = Transaction.fromJson(transactionInJson);
    groupByCategory[transaction.category]!.add(transactionInJson);
  }
  return groupByCategory;
}

Map<DateTime, double> sumTransferAmountByDay(Map<String, List<dynamic>> data) {
  final times = data['time'] ?? [];
  final amounts = data['transferAmount'] ?? [];
  final dailySums = <DateTime, double>{};

  for (var i = 0; i < times.length && i < amounts.length; i++) {
    final timeValue = times[i];
    final amountValue = amounts[i];

    DateTime date;
    if (timeValue is DateTime) {
      date = timeValue;
    } else if (timeValue is String) {
      date = DateTime.parse(timeValue);
    } else {
      continue;
    }

    date = DateTime(date.year, date.month, date.day);

    final double amountAsDouble = amountValue is double
        ? amountValue
        : amountValue is int
        ? amountValue.toDouble()
        : double.tryParse(amountValue.toString()) ?? 0.0;

    dailySums.update(
      date,
      (existing) => existing + amountAsDouble,
      ifAbsent: () => amountAsDouble,
    );
  }

  final sortedEntries = dailySums.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));

  return Map<DateTime, double>.fromEntries(sortedEntries);
}

List<double> splitTransferAmountIntoWeeks(Map<String, List<dynamic>> data) {
  final groupByDayData = sumTransferAmountByDay(data);
  final spendingDataMonthly = <double>[];
  var sum = 0.0;
  for (final entry in groupByDayData.entries) {
    sum += entry.value;
    if (entry.key.weekday == DateTime.sunday) {
      spendingDataMonthly.add(sum);
      sum = 0.0;
    }
  }

  if (sum != 0.0) {
    spendingDataMonthly.add(sum);
  }
  while (spendingDataMonthly.length < 5) {
    spendingDataMonthly.add(0.0);
  }

  return spendingDataMonthly;
}

Map<String, List<double>> splitAmounMonthInCategory(List<dynamic> data) {
  Map<String, List<double>> groupAmountWeeklyInCategory =
      <String, List<double>>{};
  Map<String, List<dynamic>> groupByCategory = filterTransactionInCategory(
    data,
  );
  for (var entry in groupByCategory.entries) {
    var listTransactionInJson = entry.value;
    var category = entry.key;
    Map<String, List<dynamic>> data = <String, List<dynamic>>{};
    for (var transactionInJson in listTransactionInJson) {
      data['time']!.add(transactionInJson['transferDate']);
      data['transferDate']!.add(transactionInJson['transferAmount']);
    }
    List<double> groupAmountIntoWeeks = splitTransferAmountIntoWeeks(data);
    groupAmountWeeklyInCategory[category] = groupAmountIntoWeeks;
  }
  return groupAmountWeeklyInCategory;
}

class AnalysisState extends ChangeNotifier {
  bool isLoading = false;
  List<Transaction> monthlyTransaction = [];
  Map<String, List<double>> groupTransactionCategoryWeekly = {};
  Future<void> loadPayload() async {
    var payloadResponse = await getPayload().catchError((err) => throw (err));
    monthlyTransaction = payloadResponse['monthly-transaction'];
    groupTransactionCategoryWeekly = splitAmounMonthInCategory(
      monthlyTransaction,
    );
  }

  Future<void> init() async {
    try {
      isLoading = true;
      final _categoryKey = [
        'Food & Dining',
        'Transportation',
        'Shopping & Retail',
        'Others'
            'Utilities & Services'
            'Healthcare & Medical'
            'Entertainment & Recreation'
            'Income',
        'Charity & Donations',
      ];
      for(var _category in _categoryKey){
        groupTransactionCategoryWeekly[_category] = List.generate(4, (index) => 0);
      }
      loadPayload();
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

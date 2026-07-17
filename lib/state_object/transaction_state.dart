
import 'dart:convert';
import 'dart:io';

import 'package:fintrack_flutter/base_class.dart';
import 'package:fintrack_flutter/date_filter.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:flutter/material.dart';
Future<dynamic> getTransaction() async {
  var response = await BaseClient().get('/transaction?limit=5&offset=0').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  var jsonTransactionData = jsonDecode(response) as List<dynamic>;
  var newMapValue = jsonTransactionData
      .map((json) => Transaction.fromJson(json))
      .toList();
  return newMapValue;
}
Future<dynamic> getTransactionDisplay() async {
  var response = await BaseClient().get('/transaction').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  var jsonTransactionData = jsonDecode(response) as List<dynamic>;
  var newMapValue = jsonTransactionData
      .map((json) => Transaction.fromJson(json))
      .toList();
  return newMapValue;
}


Future<dynamic> getTransactionInGroup() async {
  var response = await BaseClient().get('/transaction/categories').catchError((
    err,
  ) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  var jsonCategorySummaryData = json.decode(response) as List<dynamic>;
  var categorySummary= jsonCategorySummaryData
      .map((json) => CategorySummary.fromJson(json))
      .toList();
  
  return categorySummary;
}
  Future<Map<String, List<dynamic>>> getTransferAmountInRange(var startDate,var endDate) async {
    var response = await BaseClient().get('/transaction?start_date=$startDate&end_date=$endDate').catchError((err) {
      throw err;
    });
    if (response == null) throw HttpException("An error has happen");
    var jsonTransactionData = jsonDecode(response) as List<dynamic>;
    var newMapTransactionList = jsonTransactionData
        .map((json) => Transaction.fromJson(json)).toList();
    return {
      'time': newMapTransactionList.map((transaction) => DateTime.parse(transaction.transferDate)).toList(),
      'transferAmount': newMapTransactionList.map((transaction) => -transaction.transferAmount).toList(),
    };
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

    dailySums.update(date, (existing) => existing + amountAsDouble, ifAbsent: () => amountAsDouble);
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

  return spendingDataMonthly;
}


class TransactionState extends ChangeNotifier {
  // final socket = socketService;
  double balance = 0;
  List<Transaction> transaction= [];
  List<Transaction> transactionDisplay = [];
  bool isLoading = false;
  List<CategorySummary> transactionGroup = [];
  String displayName = "";
  Map<String,List<double>> monthChangeCategory={};
  Map<String, List<double>> spendingData = {
  "daily":[0,0,0,0,0,0,0],
  "weekly":[0.0,0.0,0.0,0.0,0.0,0.0,0.0],
  "monthly":[0,0,0,0],
  };
  Future<dynamic> loadTransactionInGroup() async {
    var response = await getTransactionInGroup().catchError(
      (err) => throw (err),
    );
    transactionGroup = response;
  }
  Future<dynamic> loadTransaction() async {
    var response = await getTransaction().catchError(
      (err) => throw (err),
    );
    transaction = response;
  }
  Future<dynamic> loadTransactionWeekly() async {
    Map<String, DateTime> dateData = getWeekRange(DateTime.now(), 1);
    DateTime? weekStart = dateData['week_start'];
    DateTime? weekEnd = dateData['week_end'];
    var response = await getTransferAmountInRange(weekStart, weekEnd).catchError((err) {
      throw err;
    });
    var groupByDayData = sumTransferAmountByDay(response);
    var amounts = groupByDayData.values.toList();
    while (amounts.length < 7) {
      amounts.add(0.0);
    }
    if (amounts.isNotEmpty) {
      spendingData['weekly'] = amounts;
    }
  }
  Future<dynamic> loadTransactionMonthly() async {
    Map<String,DateTime> dateData = getMonthRange(DateTime.now());
    DateTime? monthStart = dateData['month_start'];
    DateTime? monthEnd = dateData['month_end'];
    var response = await getTransferAmountInRange(monthStart,monthEnd).catchError((err) {
      throw err;
    });
    isLoading = false;
    var amounts = splitTransferAmountIntoWeeks(response);
    while (amounts.length < 5) {
      amounts.add(0.0);
    }
    spendingData['monthly'] = amounts;
  }
  Future<dynamic> loadTransactionDisplay() async {
    var response = await getTransactionDisplay().catchError((err)=>throw err);
    transactionDisplay.addAll(response);
    isLoading = false;
  }


  Future<void> init() async {
    try {
      isLoading = true;
      notifyListeners();
      await loadTransactionInGroup();
      await loadTransaction();
      await loadTransactionWeekly();
      await loadTransactionMonthly();
      await loadTransactionDisplay();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
  Future<void> refresh() async {
    await loadTransactionInGroup();
    await loadTransaction();
    await loadTransactionWeekly();
    await loadTransactionMonthly();
    await loadTransactionDisplay();
    notifyListeners();
  }
  Future<void> addTransaction(Transaction newTransaction) async {
    // Save to backend/database
    print("New Transaction is added");
    BaseClient().post('/transaction/new',newTransaction.toJson());
    refresh();
    notifyListeners();
  }
  
  Future<dynamic> deleteTransaction(String transactionId) async {
    print(transactionId);
    var response = await BaseClient().delete('/transaction/$transactionId').catchError((err) {
      throw err;
    });
    if (response == null) throw HttpException("An error has happen");
    var jsonTransactionData = jsonDecode(response) as List<dynamic>;
    var newMapValue = jsonTransactionData
        .map((json) => Transaction.fromJson(json))
        .toList();
    return newMapValue;
  }
  Future<void> updateTransaction(Transaction newTransaction) async {
    // Save to backend/database
    BaseClient().put('/transaction',newTransaction.toJson());
    refresh();
    notifyListeners();
  }
  // void startSync() {
  //   isLoading = true;
  //   socket.startSyncingStream.listen((data) {
  //     notifyListeners();
  //   });
  // }

  // void completeSync() {
  //   socket.completeSyncingStream.listen((data) async {
  //     try {
  //       await loadTransactionInGroup();
  //       await loadTransaction();
  //       await loadTransactionWeekly();
  //       await loadTransactionMonthly();
  //       await loadTransactionDisplay();
  //     } finally {
  //       isLoading = false;
  //       notifyListeners();
  //     }
  //   });
  // }
}

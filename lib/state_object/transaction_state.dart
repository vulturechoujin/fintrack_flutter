import 'dart:convert';
import 'dart:io';
import 'package:fintrack_flutter/base_class.dart';
import 'package:fintrack_flutter/date_filter.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Future<dynamic> getTransaction() async {
  var response = await BaseClient()
      .get('/transaction?limit=5&offset=0')
      .catchError((err) {
        throw err;
      });
  if (response == null) return [];
  var jsonTransactionData = jsonDecode(response) as List<dynamic>;
  var newMapValue = jsonTransactionData
      .map((json) => Transaction.fromJson(json))
      .toList();
  return newMapValue;
}

Future<List<Transaction>> getTransactionDisplay() async {
  var response = await BaseClient().get('/transaction').catchError((err) {
    throw err;
  });
  if (response == null) return [];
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
  if (response == null) return [];
  var jsonCategorySummaryData = json.decode(response) as List<dynamic>;
  var categorySummary = jsonCategorySummaryData
      .map((json) => CategorySummary.fromJson(json))
      .toList();
  return categorySummary;
}

Future<dynamic> getTransactionInGroupInMonth(int currentMonth,int currentYear) async {
  var response = await BaseClient().get('/transaction/categories?month=$currentMonth&year=$currentYear').catchError((
    err,
  ) {
    throw err;
  });
  if (response == null) return [];
  var jsonCategorySummaryData = json.decode(response) as List<dynamic>;
  var categorySummary = jsonCategorySummaryData
      .map((json) => CategorySummary.fromJson(json))
      .toList();
  return categorySummary;
}

Future<List<Transaction>> getTransactionInRange(
  DateTime startDate,
  DateTime endDate,
) async {
  var response = await BaseClient()
      .get('/transaction?start_date=$startDate&end_date=$endDate')
      .catchError((err) {
        throw err;
      });
  if (response == null)  return [];
  var jsonTransactionData = jsonDecode(response) as List<dynamic>;
  var newMapTransactionList = jsonTransactionData
      .map((json) => Transaction.fromJson(json))
      .toList();
  return newMapTransactionList;
}

//filter transaction in category
Map<String, List<Transaction>> filterTransactionInCategory(List<Transaction> data) {
  Map<String, List<Transaction>> groupByCategory = <String, List<Transaction>>{};
  for (var transaction in data) {
    if(groupByCategory[transaction.category] == null){
      groupByCategory[transaction.category] = [];
    }
    groupByCategory[transaction.category]!.add(transaction);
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
  return spendingDataMonthly;
}

Map<String, List<double>> splitAmountMonthInCategory(List<Transaction> data) {
  Map<String, List<double>> groupAmountWeeklyInCategory =
      <String, List<double>>{};
  Map<String, List<Transaction>> groupByCategory = filterTransactionInCategory(
    data,
  );
  for (var entry in groupByCategory.entries) {
    var listTransactionInJson = entry.value;
    var category = entry.key;
    Map<String, List<dynamic>> data = <String, List<dynamic>>{};
    for (var transaction in listTransactionInJson) {
      if(data['time'] == null){
        data['time'] = [];
      }
      data['time']!.add(transaction.transferDate);
      if(data['transferDate'] == null){
        data['transferDate'] = [];
      }
      data['transferDate']!.add(transaction.transferAmount);
    }
    List<double> groupAmountIntoWeeks = splitTransferAmountIntoWeeks(data);
    groupAmountWeeklyInCategory[category] = groupAmountIntoWeeks;
  }
  final categoryKey = [
    'Food & Dining',
    'Transportation',
    'Shopping & Retail',
    'Others',
    'Utilities & Services',
    'Healthcare & Medical',
    'Entertainment & Recreation',
    'Income',
    'Charity & Donations',
  ];
  
  for (var category in categoryKey) {
    if (groupAmountWeeklyInCategory[category] == null) {
      groupAmountWeeklyInCategory[category] = [];
    }
    while (groupAmountWeeklyInCategory[category]!.length < 5) {
      groupAmountWeeklyInCategory[category]!.add(0.00);
    }
  }
  return groupAmountWeeklyInCategory;
}

class TransactionState extends ChangeNotifier {
  // final socket = socketService;
  double balance = 0;
  List<Transaction> transaction = [];
  List<Transaction> transactionDisplay = [];
  bool isLoading = false;
  Map<DateTime, List<CategorySummary>> transactionGroupMonthly = {};
  List<CategorySummary> transactionGroup = [];
  String displayName = "";
  Map<String, List<double>> spendingData = {
    "daily": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    "weekly": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    "monthly": [0.0, 0.0, 0.0, 0.0],
  };
  Map<DateTime, Map<String, List<double>>> groupTransactionCategoryWeekly = {};

    //load Transaction in group 
  Future<dynamic> loadTransactionInGroup() async {
    try {
      var response = await getTransactionInGroup();
      print(response);
      transactionGroup= response;
    } catch (err) {
      print(err);
    }
  }


  //load Transaction in group monthly
  Future<dynamic> loadTransactionInGroupMonthly(DateTime today) async {
    try {
      if(transactionGroupMonthly[today]==null){
        transactionGroupMonthly[today] = [];
      }
      var response = await getTransactionInGroupInMonth(today.month,today.year);
      print(response);
      transactionGroupMonthly[today] = response;
    } catch (err) {
      if(transactionGroupMonthly[today]==null){
        transactionGroupMonthly[today] = [];
      }
    }
  }

  //load Transaction
  Future<dynamic> loadTransaction() async {
    try {
      var response = await getTransaction();
      transaction = response;
    } catch (err) {
      print(err);
    }
  }

  //load transaction weekly
  Future<dynamic> loadTransactionWeekly() async {
    try {
      Map<String, DateTime> dateData = getWeekRange(DateTime.now(), 1);
      DateTime weekStart = dateData['week_start']!;
      DateTime weekEnd = dateData['week_end']!;
      var listOfTransactions = await getTransactionInRange(weekStart, weekEnd);
      final expenseTransactions =
          listOfTransactions.where((t) => t.category != 'Income').toList();
      Map<String, List<dynamic>> data = {
        'time': expenseTransactions
            .map((transaction) => DateTime.parse(transaction.transferDate))
            .toList(),
        'transferAmount': expenseTransactions
            .map((transaction) => -transaction.transferAmount)
            .toList(),
      };

      var groupByDayData = sumTransferAmountByDay(data);
      var amounts = groupByDayData.values.toList();
      while (amounts.length < 7) {
        amounts.add(0.0);
      }
      if (amounts.isNotEmpty) {
        spendingData['weekly'] = amounts;
      }
    } catch (err) {
      print(err);
    }
  }

  //load transaction monthly
  Future<dynamic> loadTransactionMonthly(DateTime today) async {
    try {
      Map<String, DateTime> dateData = getMonthRange(today);
      DateTime monthStart = dateData['month_start']!;
      DateTime monthEnd = dateData['month_end']!;
      var listOfTransactions = await getTransactionInRange(
        monthStart,
        monthEnd,
      );
      final expenseTransactions =
          listOfTransactions.where((t) => t.category != 'Income').toList();
      Map<String, List<dynamic>> data = {
        'time': expenseTransactions
            .map((transaction) => DateTime.parse(transaction.transferDate))
            .toList(),
        'transferAmount': expenseTransactions
            .map((transaction) => -transaction.transferAmount)
            .toList(),
      };
      var amounts = splitTransferAmountIntoWeeks(data);
      while (amounts.length < 5) {
        amounts.add(0.0);
      }
      spendingData['monthly'] = amounts;
      groupTransactionCategoryWeekly[today] = splitAmountMonthInCategory(
        listOfTransactions,
      );
    } catch (err) {
      print(err);
    }
  }

  //load transaction display
  Future<dynamic> loadTransactionDisplay() async {
    try{
    var response = await getTransactionDisplay();
    transactionDisplay = response;
    isLoading = false;
    }catch(err){
      print(err);
    }
  }

  Future<void> addTransaction(Transaction newTransaction) async {
    final previousTransactions = List<Transaction>.from(transaction);
    final previousDisplayTransactions = List<Transaction>.from(transactionDisplay);
    final draftTransaction = Transaction(
      bankAccountId: newTransaction.bankAccountId,
      appAccountId: newTransaction.appAccountId,
      transferAmount: newTransaction.transferAmount,
      currency: newTransaction.currency,
      transferDate: newTransaction.transferDate,
      merchantDescription: newTransaction.merchantDescription,
      category: newTransaction.category,
    );
    transaction = [draftTransaction, ...transaction];
    transactionDisplay = [draftTransaction, ...transactionDisplay];
    notifyListeners();

    try {
      await BaseClient().post('/transaction', draftTransaction.toJson());
      await refresh();
    } catch (err) {
      transaction = previousTransactions;
      transactionDisplay = previousDisplayTransactions;
      notifyListeners();
      print(err);
    }
  }

  Future<dynamic> deleteTransaction(String transactionId) async {
    var response = await BaseClient()
        .delete('/transaction/$transactionId')
        .catchError((err) {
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
    final previousTransactions = List<Transaction>.from(transaction);
    final previousDisplayTransactions = List<Transaction>.from(transactionDisplay);

    transaction = transaction.map((transactionItem) {
      if (transactionItem.transactionId != newTransaction.transactionId) {
        return transactionItem;
      }
      return newTransaction;
    }).toList();
    transactionDisplay = transactionDisplay.map((transactionItem) {
      if (transactionItem.transactionId != newTransaction.transactionId) {
        return transactionItem;
      }
      return newTransaction;
    }).toList();
    notifyListeners();

    try {
      await BaseClient().patch('/transaction', newTransaction.toJson());
      await refresh();
    } catch (err) {
      transaction = previousTransactions;
      transactionDisplay = previousDisplayTransactions;
      notifyListeners();
      print(err);
    }
  }

  Future<void> init() async {
    var today = DateTime(DateTime.now().year, DateTime.now().month);
    try {
      isLoading = true;
      notifyListeners();
      await loadTransactionInGroupMonthly(today);
      await loadTransaction();
      await loadTransactionMonthly(today);
      await loadTransactionWeekly();
      await loadTransactionDisplay();
      await loadTransactionInGroup();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    var today = DateTime(DateTime.now().year, DateTime.now().month);
    await loadTransactionInGroupMonthly(today);
    await loadTransaction();
    await loadTransactionWeekly();
    await loadTransactionMonthly(DateTime.now());
    await loadTransactionDisplay();
    await loadTransactionInGroup();
    notifyListeners();
  }
}
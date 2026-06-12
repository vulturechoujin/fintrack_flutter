import 'dart:convert';
import 'dart:io';

import 'package:fintrack_flutter/base_class.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:fintrack_flutter/service/socket_io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Future<dynamic> getBalance() async {
  var response = await BaseClient().get('/balance').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  return response;
}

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

Future<dynamic> getTransactionInGroup() async {
  var response = await BaseClient().get('/transaction/categories').catchError((
    err,
  ) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  var jsonCategorySummaryData = jsonDecode(response) as List<dynamic>;
  var categorySummary= jsonCategorySummaryData
      .map((json) => CategorySummary.fromJson(json))
      .toList();
  
  return categorySummary;
}

Future<dynamic> getFlow() async {
  var response = await BaseClient().get('/cash-flow').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  var data = jsonDecode(response) as Map<String, dynamic>;
  return data;
}

Future<dynamic> getProfile() async {
  var response = await BaseClient().get('/profile').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
}
class HomepageProvider extends ChangeNotifier {
  final socket = socketService;
  double balance = 0;
  List<Transaction> transaction= [];
  bool isLoading = false;
  double income = 0;
  double outgoing = 0;
  List<CategorySummary> transactionGroup = [];
  String displayName = "";
  Future<dynamic> loadFlow() async {
    var response = await getFlow().catchError((err) {
      throw err;
    });
    income = (response['income'] as num).toDouble();
    outgoing = (response['outgoing'] as num).toDouble();
  }

  Future<dynamic> loadBalance() async {
    var response = await getBalance().catchError((err) {
      throw err;
    });
    balance = double.parse(response);
  }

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
  
  Future<void> init() async {
    try {
      isLoading = true;
      notifyListeners();
      await loadFlow();
      await loadBalance();
      await loadTransactionInGroup();
      await loadTransaction();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void startSync() {
    isLoading = true;
    socket.startSyncingStream.listen((data) {
      notifyListeners();
    });
  }

  void completeSync() {
    socket.completeSyncingStream.listen((data) async {
      try {
        await loadBalance();
        await loadFlow();
        await loadTransactionInGroup();
        await loadTransaction();
      } finally {
        isLoading = false;
        notifyListeners();
      }
    });
  }
}

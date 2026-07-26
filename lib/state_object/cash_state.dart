import 'dart:convert';
import 'dart:io';
import 'package:fintrack_flutter/date_filter.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:flutter/material.dart';

Future<dynamic> getBalance() async {
  var response = await BaseClient().get('/balance').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  return response;
}

Future<dynamic> getTotalFlow() async {
  var response = await BaseClient().get('/cash-flow').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  var data = jsonDecode(response) as Map<String, dynamic>;
  return data;
}

Future<dynamic> getCashFlowInRange(DateTime startDate, DateTime endDate) async {
  final startParam = Uri.encodeQueryComponent(startDate.toIso8601String());
  final endParam = Uri.encodeQueryComponent(endDate.toIso8601String());
  var response = await BaseClient()
      .get('/cash-flow?start_date=$startParam&end_date=$endParam')
      .catchError((err) {
        throw err;
      });
  if (response == null) throw HttpException("An error has happen");
  var jsonData = jsonDecode(response) as Map<String, dynamic>;
  jsonData['income_array'] = jsonData['income_array'].cast<double>();
  jsonData['outgoing_array'] = jsonData['outgoing_array'].cast<double>();
  return jsonData;
}

class CashState extends ChangeNotifier {
  // final socket = socketService;
  double balance = 0.00;
  bool isLoading = false;
  double incomeThisMonth = 0.00;
  double outgoingThisMonth = 0.00;
  double incomeTotal = 0.00;
  double outgoingTotal = 0.00;
  List<double> incomeData = [0.00];
  List<double> lineSpendingData = [0.00];

  Future<dynamic> loadFlowInTwelveMonth() async {
    try {
      dynamic dateData = getTwelveMonth(DateTime.now());
      DateTime yearStart = dateData['year_start'];
      DateTime yearEnd = dateData['year_end'];
      var response = await getCashFlowInRange(yearStart, yearEnd);
      incomeData = response['income_array'];
      lineSpendingData = response['outgoing_array'];
    } catch (err) {
      print(err);
    }
  }

  Future<dynamic> loadTotalFlow() async {
    try {
      var response = await getTotalFlow();
      incomeTotal = (response['income']).toDouble();
      outgoingTotal = (response['outgoing']).toDouble();
    } catch (err) {
      print(err);
    }
  }

  Future<dynamic> loadBalance() async {
    try{
    var response = await getBalance();
    balance = double.parse(response);
    }
    catch(err){
      print(err);
    }
  }

  Future<void> refresh() async {
    await loadTotalFlow();
    await loadBalance();
    await loadFlowInTwelveMonth();
    notifyListeners();
  }

  Future<void> init() async {
    try {
      isLoading = true;
      notifyListeners();
      await loadTotalFlow();
      await loadBalance();
      await loadFlowInTwelveMonth();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
import 'dart:convert';
import 'dart:io';
import 'package:fintrack_flutter/date_filter.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:fintrack_flutter/service/socket_io.dart';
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

Future<dynamic> getCashFlowInRange(startDate, endDate) async {
  var response = await BaseClient()
      .get('/cash-flow?start_date=$startDate&end_date=$endDate')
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
    dynamic dateData = getTwelveMonth(DateTime.now());
    DateTime yearStart = dateData['year_start'];
    DateTime yearEnd = dateData['year_end'];
    print(yearStart);
    print(yearEnd);
    var response = await getCashFlowInRange(yearStart, yearEnd).catchError((
      err,
    ) {
      throw err;
    });
    isLoading = false;
    incomeData = response['income_array'];
    lineSpendingData = response['outgoing_array'];

  }

  Future<dynamic> loadTotalFlow() async {
    var response = await getTotalFlow().catchError((err) {
      throw err;
    });

    incomeTotal = (response['income']).toDouble();
    outgoingTotal = (response['outgoing']).toDouble();
  }

  // Future<dynamic> loadFlowThisMonth() async {
  //   dynamic data = getMonthRange(DateTime.now());
  //   DateTime monthStart = data['month_start'];
  //   DateTime monthEnd = data['month_end'];
  //   var response = await getCashFlowInRange(monthStart, monthEnd).catchError((
  //     err,
  //   ) {
  //     throw err;
  //   });
  //   if (response['income'].length != 0) {
  //     incomeThisMonth = (response['income']);
  //   }
  //   if (response['outgoing'].length != 0) {
  //     outgoingThisMonth = (response['outgoing']);
  //   }
  // }

  Future<dynamic> loadBalance() async {
    var response = await getBalance().catchError((err) {
      throw err;
    });
    balance = double.parse(response);
  }
  Future<void> refresh() async {
      await loadTotalFlow();
      // await loadFlowThisMonth();
      await loadBalance();
      // await loadFlowInTwelveMonth();
    notifyListeners();
  }

  Future<void> init() async {
    try {
      isLoading = true;
      notifyListeners();
      await loadTotalFlow();
      // await loadFlowThisMonth();
      await loadBalance();
      // await loadFlowInTwelveMonth();
    } finally {
      isLoading = false;
      notifyListeners();
    }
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
  //     await loadBalance();
  //     await loadTotalFlow();
  //     await loadFlowThisMonth();
  //     await loadFlowInTwelveMonth();
  //     } finally {
  //       isLoading = false;
  //       notifyListeners();
  //     }
  //   });
  // }
}

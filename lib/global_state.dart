import 'dart:convert';
import 'dart:io';

import 'package:fintrack_flutter/base_class.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:fintrack_flutter/service/socket_io.dart';
import 'package:flutter/material.dart';
Future<dynamic> getBalance() async {
  var response = await BaseClient().get('/').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  return response;
}

Future<dynamic> getTransaction() async {
  var response = await BaseClient().get('/').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  var jsonTransactionData = jsonDecode(response) as List<dynamic>;
  var newMapValue = jsonTransactionData
      .map((json) => Transaction.fromJson(json))
      .toList();
  return newMapValue;
}
Future<dynamic> getProfile() async{
  var response = await BaseClient().get('/profile').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
}
class HomepageProvider extends ChangeNotifier {
  final socket = socketService;
  double balance = 0;
  List<Transaction> transactions =[];
  bool isLoading = false;
  double income = 0;
  double outgoing = 0;
  Map<String,List<Transaction>> transactionGroup= Map();
  String displayName = "";
  void startSync() {
    isLoading = true;
    socket.startSyncingStream.listen((data){
      notifyListeners();
    });
  }

  void completeSync() {
    isLoading = false;
    socket.completeSyncingStream.listen((data){
      notifyListeners();
    });
  }
}

import 'dart:convert';

import 'package:fintrack_flutter/base_class.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:flutter/material.dart';
Future<List<Insight>> getInsight() async {
  var response = await BaseClient()
      .get('/transaction?limit=5&offset=0')
      .catchError((err) {
        throw err;
      });
  if (response == null) return [];
  var jsonTransactionData = jsonDecode(response) as List<dynamic>;
  var newMapValue = jsonTransactionData
      .map((json) => Insight.fromJson(json))
      .toList();
  return newMapValue;
}

class InsightState extends ChangeNotifier {
  bool isLoading = false;
  List<Insight> insightList = [];


  Future<void> init() async {
    try {
      isLoading = true;
      notifyListeners();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
  Future<void> loadTransaction() async{
    try{
      isLoading = true;
      notifyListeners();
      insightList = await getInsight();
      isLoading = false;
      notifyListeners();
    }
    catch(err){
      print(err);
    }
  }
  Future<void> refresh() async {
    notifyListeners();
  }
}

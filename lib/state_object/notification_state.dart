import 'dart:convert';
import 'dart:io';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/base_class.dart';
Future<dynamic> getNotification() async {
  var response = await BaseClient().get('/notifications').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException("An error has happen");
  var jsonNotificationData = jsonDecode(response) as List<dynamic>;
  var newMapValue = jsonNotificationData.map((json)=>Notice.fromJson(json));
  return newMapValue;
  }

class CashState extends ChangeNotifier {
  // final socket = socketService;
  bool isLoading = false;
  List<Notice> listOfNotification = [];
  Future<dynamic> loadNotification() async {
    var response = await getNotification().catchError((err){
      throw err;
    });
    listOfNotification = response;    
  }

  Future<void> init() async {
    try {
      isLoading = true;
      notifyListeners();
      await loadNotification();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

import 'package:flutter/material.dart';

class SyncState extends ChangeNotifier {
  bool isUpdating = false;

  void startSync() {
    isUpdating = true;
    notifyListeners();
  }

  void completeSync() {
    isUpdating = false;
    notifyListeners();
  }
}
final globalSyncState = SyncState();
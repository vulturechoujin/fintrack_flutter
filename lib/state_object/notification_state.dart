import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:fintrack_flutter/notification_service.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:fintrack_flutter/service/socket_io.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/base_class.dart';

Future<List<AppNotification>> getNotification() async {
  final response = await BaseClient().get('/notifications').catchError((err) {
    throw err;
  });
  if (response == null) throw HttpException('An error has happen');

  final jsonNotificationData = jsonDecode(response) as List<dynamic>;
  final notificationList = jsonNotificationData
      .map((json) => AppNotification.fromJson(json))
      .toList();
  return notificationList;
}

class AppNotificationState extends ChangeNotifier {
  StreamSubscription? _subscription;
  bool isLoading = false;
  List<AppNotification> listOfNotification = [];
  String selectedFilter = 'All';
  final socket = socketService;
  static const List<String> filters = ['All', 'Spending', 'Goals', 'Alerts'];

  int countFor(String filter) {
    if (filter == 'All') return listOfNotification.length;
    return listOfNotification.where((n) => n.notificationType == filter).length;
  }

  List<AppNotification> get filtered {
    if (selectedFilter == 'All') return listOfNotification;
    return listOfNotification
        .where((n) => n.notificationType == selectedFilter)
        .toList();
  }

  Map<String, List<AppNotification>> get grouped {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final groups = <String, List<AppNotification>>{};
    for (final n in filtered) {
      final date = DateTime(
        n.notificationCreatedAt.year,
        n.notificationCreatedAt.month,
        n.notificationCreatedAt.day,
      );
      final String label;
      if (date == today) {
        label = 'Today';
      } else if (date == yesterday) {
        label = 'Yesterday';
      } else {
        label = '${date.day}/${date.month}/${date.year}';
      }
      groups.putIfAbsent(label, () => []).add(n);
    }
    return groups;
  }

  Future<void> refresh() async => loadNotification();

  void setSelectedFilter(String filter) {
    selectedFilter = filter;
    notifyListeners();
  }

  Future<void> loadNotification() async {
    try {
      final response = await getNotification();
      listOfNotification = response;
    } catch (err) {
      rethrow;
    }
  }

  Future<void> init() async {
    _subscription = socket.notificationStream.listen(
      onNotification,
    );
    try {
      isLoading = true;
      notifyListeners();
      await loadNotification();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAllRead() async {
    for (var i = 0; i < listOfNotification.length; i++) {
      final n = listOfNotification[i];
      listOfNotification[i] = AppNotification(
        notificationId: n.notificationId,
        appAccountId: n.appAccountId,
        notificationType: n.notificationType,
        notificationTitle: n.notificationTitle,
        notificationMessage: n.notificationMessage,
        notificationIsRead: true,
        notificationCreatedAt: n.notificationCreatedAt,
      );
    }
    notifyListeners();
  }

  void onNotification(dynamic data){
    isLoading = true;
      try {
        NotificationService.showSimpleNotificationTest();
        var notificationsInJson = data as List<dynamic>;
        List<AppNotification> notificationList = notificationsInJson
            .map((json) => AppNotification.fromJson(json))
            .toList();
        for (AppNotification newNotification in notificationList) {
          NotificationService.showSimpleNotification(newNotification);
        }
        refresh();
        notifyListeners();
      } catch (err) {
        print(err);
      }
  }

  @override
  void dispose() {
    super.dispose();
    socket.disconnect();
    _subscription?.cancel();
    _subscription = null;
  }

  void clearAll() {
    listOfNotification.clear();
    notifyListeners();
  }
}

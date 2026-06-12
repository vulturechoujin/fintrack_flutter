import 'package:fintrack_flutter/notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

void showSimpleNotification() async {
  var androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'transaction_alert', 'Transaction Alert',channelDescription: 'Notifications about new bank transactions',
      importance: Importance.max, priority: Priority.high, ticker: 'ticker');
  var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics);
  await NotificationService.plugin.show(
    id:0,
    title:'Title',
    body:'Body',
    notificationDetails: platformChannelSpecifics,
  );
}

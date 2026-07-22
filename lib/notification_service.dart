import 'package:fintrack_flutter/base_class.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (details) {
        if (details.input != null) {}
      },
    );
  }
    static Future<void> showSimpleNotificationTest() async {
    var androidPlatformChannelSpecifics = const AndroidNotificationDetails(
      'spending_alert',
      'Spending Alert',
      channelDescription: 'Abnormal spending',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );
    var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );
    await plugin.show(
      id: 0,
      title: 'Something',
      body: 'Something',
      notificationDetails: platformChannelSpecifics,
    );
  }

  static Future<void> showSimpleNotification(AppNotification notification) async {
    print(notification);
    var androidPlatformChannelSpecifics = const AndroidNotificationDetails(
      'spending_alert',
      'Spending Alert',
      channelDescription: 'Abnormal spending',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );
    var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );
    await plugin.show(
      id: 0,
      title: notification.notificationTitle,
      body: notification.notificationMessage,
      notificationDetails: platformChannelSpecifics,
    );
  }
}
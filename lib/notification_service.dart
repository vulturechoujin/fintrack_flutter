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

  static Future<void> showSimpleNotification() async {
    var androidPlatformChannelSpecifics = const AndroidNotificationDetails(
      'transaction_alert',
      'Transaction Alert',
      channelDescription: 'Notifications about new bank transactions',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );
    var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );
    await plugin.show(
      id: 0,
      title: 'Title',
      body: 'Something is happening',
      notificationDetails: platformChannelSpecifics,
    );
  }
}
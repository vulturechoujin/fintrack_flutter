import 'package:fintrack_flutter/notification_service.dart';
import 'package:fintrack_flutter/service/socket_io.dart';
import 'package:fintrack_flutter/state_object/analysis_state.dart';
import 'package:fintrack_flutter/state_object/cash_state.dart';
import 'package:fintrack_flutter/state_object/goal_state.dart';
import 'package:fintrack_flutter/state_object/notification_state.dart';
import 'package:fintrack_flutter/state_object/transaction_state.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/screens/entry_screen.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PermissionStatus status = await Permission.notification.request();
  await NotificationService.initialize();
  await Supabase.initialize(
    url: "https://olylkdfpddtotrkjduli.supabase.co",
    anonKey: "sb_publishable_XP50_2QcGBjfrljWZKnAbg_HqZIyReK",
  );  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});  
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CashState()),
        ChangeNotifierProvider(create: (_) => TransactionState()),
        ChangeNotifierProvider(create: (_) => GoalState()),
        ChangeNotifierProvider(create: (_) => AnalysisState()),
        ChangeNotifierProvider(create: (_) => AppNotificationState()),
      ],
      child: MaterialApp(
        title: 'NUSave',
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          overscroll: false,
        ),
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.background,
        ),
        home: EntryScreen(),
      ),
    );
  }
}

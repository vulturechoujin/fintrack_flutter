import 'package:flutter/material.dart';
import 'package:fintrack_flutter/screens/entry_screen.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://olylkdfpddtotrkjduli.supabase.co',
    anonKey: 'YOUR_SUPABASE_ANON_KEY',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NUSave',
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const EntryScreen(),
    );
  }
}

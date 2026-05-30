import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';
import 'package:fintrack_flutter/screens/login_screen.dart';
import 'package:fintrack_flutter/screens/home_screen.dart';

class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key});

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  @override
  void initState() {
    super.initState();
    /*
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        final session = Supabase.instance.client.auth.currentSession;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => session != null ? const HomeScreen() : const LoginScreen(),
          ),
        );
      }
    });
    */

    initialize();
  }

  Future<void> initialize() async {
    // run minimum splash time and data loading in parallel
    final results = await Future.wait([
      Future.delayed(const Duration(milliseconds: 1500)),
      loadAppData(),
    ]);

    final session = results[1] as Map<String, dynamic>?;

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => session != null
              ? HomeScreen(displayName: session['displayName'])
              : const LoginScreen(),
        ),
      );
    }
  }

  Future<Map<String, dynamic>?> loadAppData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return null;

    final displayName = user.userMetadata?['display_name'] ?? 'Student';
    return {'displayName': displayName};
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.attach_money,
                color: Colors.white,
                size: 56,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'NUSave',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'National University of Singapore',
              style: AppTextStyles.subtitle,
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 3,
            ),
          ],
        ),
      ),
    );
  }
}

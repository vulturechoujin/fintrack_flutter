import 'dart:async';
import 'dart:convert';
import 'package:fintrack_flutter/global_state.dart';
import 'package:fintrack_flutter/screens/login_screen.dart';
import 'package:fintrack_flutter/screens/spending_overview.dart';
import 'package:fintrack_flutter/screens/categories_screen.dart';
import 'package:fintrack_flutter/service/socket_io.dart';
import 'package:fintrack_flutter/utils/recent_transactions.dart';
import 'package:fintrack_flutter/utils/top_category.dart';
import 'package:fintrack_flutter/service/base_client.dart'; // Import your BaseClient layout framework
import 'package:flutter/material.dart';
import 'package:plaid_flutter/plaid_flutter.dart'; // Native Plaid overlay dependency
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  final String? displayName;
  const HomeScreen({super.key, this.displayName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final socket = socketService;
  String displayName = 'student';
  
  // Instantiating your existing HTTP core wrapper client
  final BaseClient _apiClient = BaseClient();

  @override
  void initState() {
    socket.connect();
    super.initState();
  }

  @override
  void dispose() {
    socket.disconnect();
    super.dispose();
  }

  /// Triggers the dynamic Plaid overlay configuration lifecycle sequence
  Future<void> _launchPlaidLink() async {
    try {
      // 1. Automatically pulls active user UUID context parameters from Supabase session storage
      final currentUserId = Supabase.instance.client.auth.currentSession?.user.id ?? 'anonymous_user';

      // 2. Fetch the link token using your app's standard POST client handler
      // This will automatically route to /api/plaid/create_link_token relative to your AppConfig.apiBaseUrl
      final responseString = await _apiClient.post(
        '/api/plaid/create_link_token', 
        {'userId': currentUserId}
      );

      if (responseString == null) throw Exception("Empty response received from backend api pipeline.");
      
      final linkToken = jsonDecode(responseString)['link_token'];
      LinkTokenConfiguration configuration = LinkTokenConfiguration(token: linkToken);

      // 3. Bind result handlers to track native client platform callback triggers
      PlaidLink.onSuccess.listen((LinkSuccess success) async {
        debugPrint("Plaid Handshake Success! Public Token: ${success.publicToken}");

        // 4. Trade public link keys for stable system access tokens via your BaseClient setup
        final exchangeResult = await _apiClient.post(
          '/api/plaid/exchange_public_token',
          {
            'public_token': success.publicToken,
            'userId': currentUserId,
          },
        );

        if (exchangeResult != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bank account matched and synchronized successfully!')),
          );
        }
      });

      PlaidLink.onExit.listen((LinkExit exit) {
        debugPrint("User dropped out of independent bank selection pane: ${exit.error?.description}");
      });

      // 5. Present the native bank linkage frame layout interface to the user
      await PlaidLink.create(configuration: configuration);
      PlaidLink.open();

    } catch (e) {
      debugPrint("Plaid link channel process thrown exception: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not complete bank linking operation: $e')),
        );
      }
    }
  }

  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Welcome back,',
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                          Text(
                            displayName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'link_bank') _launchPlaidLink();
                          if (value == 'signout') signOut();
                        },
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'link_bank',
                            child: Row(
                              children: [
                                Icon(Icons.link, size: 18, color: Colors.blue),
                                SizedBox(width: 8),
                                Text(
                                  'Link Bank Account',
                                  style: TextStyle(
                                    color: Colors.blue,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuDivider(),
                          const PopupMenuItem(
                            value: 'signout',
                            child: Row(
                              children: [
                                Icon(Icons.logout, size: 18, color: Colors.red),
                                SizedBox(width: 8),
                                Text(
                                  'Sign out',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Total Balance',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Consumer<HomepageProvider>(
                    builder: (context, provider, child) {
                      return provider.isLoading
                          ? const CircularProgressIndicator()
                          : Text(
                              '\$${provider.balance.toStringAsFixed(2)}',
                              style: AppTextStyles.balance,
                            );
                    },
                  ),
                  const SizedBox(height: 16),
                  Consumer<HomepageProvider>(
                    builder: (context, provider, child) {
                      return provider.isLoading
                          ? const CircularProgressIndicator()
                          : Row(
                              spacing: 8,
                              children: [
                                Expanded(
                                  child: _buildStatChip(
                                    label: 'Expense',
                                    amount: provider.outgoing.toStringAsFixed(2),
                                    isIncome: false,
                                  ),
                                ),
                                Expanded(
                                  child: _buildStatChip(
                                    label: 'Expense',
                                    amount: provider.income.toStringAsFixed(2),
                                    isIncome: true,
                                  ),
                                ),
                              ],
                            );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Spending Overview',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'This Week',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const OverviewScreen()),
                    );
                  },
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSizes.radiusCard),
                    ),
                    child: const Center(
                      child: Text(
                        'Chart coming soon',
                        style: TextStyle(color: AppColors.textGrey),
                      ),
                    ),
                  ),
                ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CategoriesScreen()),
                );
              },
              child: TopCategory(),
            ),
            RecentTransactions(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip({
    required String label,
    required String amount,
    required bool isIncome,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isIncome ? Icons.arrow_downward : Icons.arrow_upward,
            color: isIncome ? AppColors.income : AppColors.expense,
            size: 16,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Text(
                amount,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:fintrack_flutter/base_class.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:fintrack_flutter/screens/login_screen.dart';
import 'package:fintrack_flutter/screens/spending_overview.dart';
import 'package:fintrack_flutter/service/socket_io.dart';
import 'package:flutter/material.dart';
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
  double? _balance;
  List<Transaction>? _transactionList;
  late StreamSubscription balanceSubscription;
  late StreamSubscription transactionSubscription;
  String displayName = 'student';
  @override
  void initState() {
    super.initState();
    socketService.connect();
    loadBalance();
    loadTransaction();
    balanceSubscription = socket.balanceStream.listen((newBalance) {
      setState(() {
        _balance = newBalance;
      });
    });
    transactionSubscription = socket.transactionSream.listen((
      newTransaction,
    ) async {
      final data = await getTransaction();
      setState(() {
        _transactionList = data;
      });
    });
  }

  Future<dynamic> getBalance() async {
    var response = await BaseClient().get('/get-balance').catchError((err) {
      throw err;
    });
    if (response == null) throw HttpException("An error has happen");
    return response;
  }

  Future<dynamic> getTransaction() async {
    var response = await BaseClient().get('/get-transaction').catchError((err) {
      throw err;
    });
    if (response == null) throw HttpException("An error has happen");
    var jsonTransactionData = jsonDecode(response) as List<dynamic>;
    var newMapValue = jsonTransactionData
        .map((json) => Transaction.fromJson(json))
        .toList();
    return newMapValue;
  }

  Future<void> loadBalance() async {
    try {
      final newBalance = await getBalance();
      setState(() {
        _balance = double.parse(newBalance);
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> loadTransaction() async {
    try {
      final newTransactionList = await getTransaction();
      setState(() {
        _transactionList = newTransactionList;
      });
    } catch (e) {
      rethrow;
    }
  }

  @override
  void dispose() {
    socket.disconnect();
    super.dispose();
  }

  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false, // clears entire navigation stack
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          //blue header card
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
                // Welcome + avatar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        Text(
                          displayName,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'signout') signOut();
                      },
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      itemBuilder: (context) => [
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
                // Total balance label
                Text(
                  _balance != null
                      ? '\$${_balance!.toStringAsFixed(2)}'
                      : '...',
                  style: AppTextStyles.balance,
                ),

                // Balance amount
                // const Text('\$1,247.60', style: AppTextStyles.balance),
                const SizedBox(height: 16),

                // Income + Expense chips
                Row(
                  children: [
                    Text("ABC"),
                    Text("DEF"),
                  ], //to be revert later :)))
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          //spending overview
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
          Expanded(
            child: _transactionList == null
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _transactionList!.length,
                    itemBuilder: (context, index) {
                      final transaction = _transactionList![index];

                      return Text(
                        transaction.transferType +
                            " " +
                            transaction.transferAmount.toStringAsFixed(2) +
                            " " +
                            transaction.currency,
                      );
                    },
                  ),
          ),
        ],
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

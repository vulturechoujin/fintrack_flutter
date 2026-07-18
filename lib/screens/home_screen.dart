import 'dart:async';
import 'package:fintrack_flutter/screens/login_screen.dart';
import 'package:fintrack_flutter/screens/spending_overview.dart';
import 'package:fintrack_flutter/screens/categories_screen.dart';
import 'package:fintrack_flutter/screens/transaction_modal.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:fintrack_flutter/state_object/cash_state.dart';
import 'package:fintrack_flutter/state_object/transaction_state.dart';
import 'package:fintrack_flutter/utils/recent_transactions-proto.dart';
import 'package:fintrack_flutter/utils/top_category-proto.dart';
import 'package:fintrack_flutter/widgets/bottom_nav_bar.dart'; 
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fintrack_flutter/utils/homeScreenWidgets/weeklySpendingChart.dart';

class HomeScreen extends StatefulWidget {
  final String? displayName;
  const HomeScreen({super.key, this.displayName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // final socket = socketService;
  String displayName = 'student';

  @override
  void initState() {
    // socket.connect();
    super.initState();
  }

  @override
  void dispose() {
    // socket.disconnect();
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

  // NEW: bottom sheet replacing the old pinned action bar
  void _showActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.inputBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              _buildActionButton(
                icon: Icons.add_circle_outline,
                label: 'Add Transaction',
                sublabel: 'Create, edit or delete',
                iconBgColor: AppColors.primaryDark,
                iconColor: Colors.white,
                onTap: () {
                  Navigator.pop(sheetContext); // close sheet first
                  showGeneralDialog(
                    context: context,
                    barrierDismissible: true,
                    barrierLabel: 'Add Transaction',
                    barrierColor: Colors.black.withValues(alpha: 0.3),
                    pageBuilder: (_, __, ___) => TransactionModal(
                      onTransactionAdded: (transaction) async {
                        await context.read<TransactionState>().addTransaction(transaction);
                        debugPrint('New transaction: ${transaction.merchantDescription}');
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                icon: Icons.picture_as_pdf_outlined,
                label: 'Parse PDF',
                sublabel: 'Import bank statement',
                iconBgColor: const Color(0xFFEDE9FE),
                iconColor: const Color(0xFF7C3AED),
                onTap: () async {
                  Navigator.pop(sheetContext); // close sheet first
                  final result = await FilePicker.platform.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: ['pdf'],
                  );

                  if (result != null) {
                    final file = result.files.single;
                    debugPrint('Picked: ${file.name} at ${file.path}');
                    BaseClient().sendPDF(file);
                    if (context.mounted) {
                      await context.read<CashState>().refresh();
                      await context.read<TransactionState>().refresh();
                    }
                    // TODO: send file.path to FastAPI POST /parse-pdf endpoint
                    // On success: refresh HomepageProvider + TransactionsScreen
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0), // NEW
      floatingActionButton: FloatingActionButton(
        // NEW: replaces the old pinned action bar
        backgroundColor: AppColors.primary,
        onPressed: () => _showActionSheet(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24), // was 100, no more pinned action bar to clear
        child: Column(
          children: [
            // blue header card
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
                          const Text(
                            'Welcome back,',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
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
                  Consumer<CashState>(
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

                  // Income + Expense chips
                  Consumer<CashState>(
                    builder: (context, provider, child) {
                      return provider.isLoading
                          ? const CircularProgressIndicator()
                          : Row(
                              spacing: 8,
                              children: [
                                Expanded(
                                  child: _buildStatChip(
                                    label: 'Expense',
                                    amount: provider.outgoingTotal.toStringAsFixed(2),
                                    isIncome: false,
                                  ),
                                ),

                                Expanded(
                                  child: _buildStatChip(
                                    label: 'Income',
                                    amount: provider.incomeTotal.toStringAsFixed(2),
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

            // Spending overview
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
                    child: AbsorbPointer(
                      child: const WeeklySpendingChart(),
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
                  MaterialPageRoute(builder: (_) => CategoriesScreen()),
                );
              },
              child: TopCategory(),
            ),

            const SizedBox(height: 24),

                  RecentTransactions(),
                ],
              ),
            ),

            // Action buttons — direct Stack child
            //Add transaction button and parse PDF button
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                top: false, // only apply bottom safe area
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    border: Border(
                      top: BorderSide(color: AppColors.inputBorder, width: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          icon: Icons.add_circle_outline,
                          label: 'Add Transaction',
                          sublabel: 'Create, edit or delete',
                          iconBgColor: AppColors.primaryDark,
                          iconColor: Colors.white,
                          onTap: () {
                            showGeneralDialog(
                              context: context,
                              barrierDismissible: true,
                              barrierLabel: 'Add Transaction',
                              barrierColor: Colors.black.withValues(alpha: 0.3),
                              pageBuilder: (_, __, ___) => TransactionModal(
                                onTransactionAdded: (transaction) async {
                                  await context
                                      .read<TransactionState>()
                                      .addTransaction(transaction);
                                  if (context.mounted) {
                                    await context.read<CashState>().refresh();
                                  }
                                  // On success: refresh HomepageProvider (balance, income, outgoing)
                                  // and TransactionsScreen list for the current month
                                  debugPrint(
                                    'New transaction: ${transaction.merchantDescription}',
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionButton(
                          icon: Icons.picture_as_pdf_outlined,
                          label: 'Parse PDF',
                          sublabel: 'Import bank statement',
                          iconBgColor: const Color(0xFFEDE9FE),
                          iconColor: const Color(0xFF7C3AED),
                          onTap: () async {
                            final result = await FilePicker.platform.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['pdf'],
                            );

                            if (result != null) {
                              final file = result.files.single;
                              debugPrint(
                                'Picked: ${file.name} at ${file.path}',
                              );
                              BaseClient().sendPDF(file);
                              if (context.mounted) {
                                await context.read<CashState>().refresh();
                                await context
                                    .read<TransactionState>()
                                    .refresh();
                              }
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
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
            isIncome ? Icons.arrow_upward : Icons.arrow_downward,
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

Widget _buildActionButton({
  required IconData icon,
  required String label,
  required String sublabel,
  required Color iconBgColor,
  required Color iconColor,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusCard),
        border: Border.all(color: AppColors.inputBorder, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(AppSizes.radiusIcon),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                sublabel,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
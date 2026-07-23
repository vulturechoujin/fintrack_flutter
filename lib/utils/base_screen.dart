import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/widgets/bottom_nav_bar.dart';

class BaseScreenLayout extends StatelessWidget {
  final String title;
  final Widget? headerSummaryCard; // For that custom glass balance overlay
  final List<Widget> bodyChildren;
  final VoidCallback? onBackPress;
  final int? currentTabIndex; // NEW: null = no bottom nav bar shown

  const BaseScreenLayout({
    super.key,
    required this.title,
    this.headerSummaryCard,
    required this.bodyChildren,
    this.onBackPress,
    this.currentTabIndex, // NEW
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background, // Maps to your AppColors.background
      bottomNavigationBar: currentTabIndex != null // NEW
          ? BottomNavBar(currentIndex: currentTabIndex!)
          : null,
      body: Column(
        children: [
          // Standardized Blue Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24, topPadding + 20, 24, 24),
            decoration: const BoxDecoration(
              color: AppColors.primary, // Maps to your AppColors.primary
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Action Header Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: onBackPress ?? () => Navigator.maybePop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha:0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16),
                      ),
                    ),
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha:0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person, color: Colors.white, size: 18),
                    ),
                  ],
                ),
                if (headerSummaryCard != null) ...[
                  const SizedBox(height: 24),
                  headerSummaryCard!,
                ],
              ],
            ),
          ),

          // Scrollable Body Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: bodyChildren,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
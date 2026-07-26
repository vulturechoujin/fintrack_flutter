import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/screens/home_screen.dart';
import 'package:fintrack_flutter/screens/transactions_screen.dart';
import 'package:fintrack_flutter/screens/categories_screen.dart';
import 'package:fintrack_flutter/screens/spending_overview.dart';
import 'package:fintrack_flutter/screens/goals_screen.dart';
import 'package:fintrack_flutter/screens/notifications_screen.dart'; 

class BottomNavBar extends StatelessWidget {
  final int currentIndex;

  const BottomNavBar({super.key, required this.currentIndex});

  static const List<_NavItem> _items = [
    _NavItem(icon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.receipt_long_rounded, label: 'Transactions'),
    _NavItem(icon: Icons.category_rounded, label: 'Categories'),
    _NavItem(icon: Icons.pie_chart_rounded, label: 'Overview'),
    _NavItem(icon: Icons.flag_rounded, label: 'Goals'),
    _NavItem(icon: Icons.notifications_rounded, label: 'Alerts'), 
  ];

  void _onTap(BuildContext context, int index) {
    if (index == currentIndex) return;

    if (index == 0) {
      // Going back to Home: return to the existing root instead of
      // stacking a brand-new Home screen on top.
      Navigator.popUntil(context, (route) => route.isFirst);
      return;
    }

    final Widget destination = switch (index) {
      1 => const TransactionsScreen(),
      2 => CategoriesScreen(),
      3 => const OverviewScreen(),
      4 => const GoalsScreen(),
      5 => const NotificationsScreen(),
      _ => throw ArgumentError('Invalid nav index: $index'),
    };

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppColors.inputBorder, width: 0.5),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_items.length, (index) {
            final item = _items[index];
            final isActive = index == currentIndex;
            final color = isActive ? AppColors.primary : AppColors.textGrey;

            return GestureDetector(
              onTap: () => _onTap(context, index),
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.icon, color: color, size: 22), // slightly smaller, 6 items now
                  const SizedBox(height: 2),
                  Text(
                    item.label,
                    style: TextStyle(
                      color: color,
                      fontSize: 9, // slightly smaller to fit 6 labels
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
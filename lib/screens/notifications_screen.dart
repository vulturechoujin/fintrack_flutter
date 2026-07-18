import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/notifications/base_model.dart';
import 'package:fintrack_flutter/utils/notifications/notification_card.dart';
import 'package:fintrack_flutter/widgets/bottom_nav_bar.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'All';

  // TODO: Replace with GET /notifications?accountId=...
  final List<AppNotification> _notifications = [
    AppNotification(
      notificationId: 'n1',
      appAccountId: 'u1',
      notificationType: 'Spending',
      notificationTitle: 'Budget Alert',
      notificationMessage: 'Food & Dining is at 86% of your \$400 budget this month.',
      notificationIsRead: false,
      notificationCreatedAt: DateTime.now().subtract(const Duration(minutes: 2)),
    ),
    AppNotification(
      notificationId: 'n2',
      appAccountId: 'u1',
      notificationType: 'Spending',
      notificationTitle: 'New Transaction',
      notificationMessage: "McDonald's — charged to your main account.",
      notificationIsRead: false,
      notificationCreatedAt: DateTime.now().subtract(const Duration(minutes: 18)),
    ),
    AppNotification(
      notificationId: 'n3',
      appAccountId: 'u1',
      notificationType: 'Goals',
      notificationTitle: 'Goal Milestone',
      notificationMessage: "Tuition Fund reached 64%! You're on track for August.",
      notificationIsRead: false,
      notificationCreatedAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    AppNotification(
      notificationId: 'n4',
      appAccountId: 'u1',
      notificationType: 'Spending',
      notificationTitle: 'New Transaction',
      notificationMessage: 'Uber — charged to your travel card.',
      notificationIsRead: true,
      notificationCreatedAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    AppNotification(
      notificationId: 'n5',
      appAccountId: 'u1',
      notificationType: 'Alerts',
      notificationTitle: 'Auto-Save Complete',
      notificationMessage: 'Monthly \$125 added to New Laptop goal automatically.',
      notificationIsRead: true,
      notificationCreatedAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
  ];

  static const List<String> _filters = ['All', 'Spending', 'Goals', 'Alerts'];

  int _countFor(String filter) {
    if (filter == 'All') return _notifications.length;
    return _notifications.where((n) => n.notificationType == filter).length;
  }

  List<AppNotification> get _filtered {
    if (_selectedFilter == 'All') return _notifications;
    return _notifications.where((n) => n.notificationType == _selectedFilter).toList();
  }

  // Groups by day label — mirrors the pattern used in transactions_screen.dart
  Map<String, List<AppNotification>> get _grouped {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final Map<String, List<AppNotification>> groups = {};
    for (final n in _filtered) {
      final date = DateTime(
        n.notificationCreatedAt.year,
        n.notificationCreatedAt.month,
        n.notificationCreatedAt.day,
      );
      final String label;
      if (date == today) {
        label = 'Today';
      } else if (date == yesterday) {
        label = 'Yesterday';
      } else {
        label = '${date.day}/${date.month}/${date.year}';
      }
      groups.putIfAbsent(label, () => []).add(n);
    }
    return groups;
  }

  void _markAllRead() {
    // TODO: PATCH /notifications/mark-all-read
    setState(() {
      for (var i = 0; i < _notifications.length; i++) {
        final n = _notifications[i];
        _notifications[i] = AppNotification(
          notificationId: n.notificationId,
          appAccountId: n.appAccountId,
          notificationType: n.notificationType,
          notificationTitle: n.notificationTitle,
          notificationMessage: n.notificationMessage,
          notificationIsRead: true,
          notificationCreatedAt: n.notificationCreatedAt,
        );
      }
    });
  }

  void _clearAll() {
    // TODO: DELETE /notifications?accountId=...
    setState(() {
      _notifications.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final unreadCount = _notifications.where((n) => !n.notificationIsRead).length;
    final groups = _grouped;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const BottomNavBar(currentIndex: 5),
      body: Column(
        children: [
          // Blue header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24, top + 20, 24, 24),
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
                        Row(
                          children: [
                            const Text(
                              'Notifications',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person, color: Colors.white, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    GestureDetector(
                      onTap: _markAllRead,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check, color: Colors.white, size: 14),
                            SizedBox(width: 6),
                            Text('Mark all read', style: TextStyle(color: Colors.white, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: _clearAll,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.delete_outline, color: Colors.white, size: 14),
                            SizedBox(width: 6),
                            Text('Clear all', style: TextStyle(color: Colors.white, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Filter chips
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = _selectedFilter == filter;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedFilter = filter),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.inputFill,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            filter,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textDark,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white.withOpacity(0.25) : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_countFor(filter)}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : AppColors.textGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Grouped list
          Expanded(
            child: groups.isEmpty
                ? Center(
                    child: Text(
                      'No notifications',
                      style: TextStyle(fontSize: 14, color: AppColors.textGrey),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final entry in groups.entries) ...[
                          Text(
                            entry.key.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textGrey,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final n in entry.value) NotificationCard(notification: n),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/utils/goals/base_model.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
import 'package:fintrack_flutter/utils/goals/goal_summary_card.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  // TODO: Replace with GET /goals (FastAPI) or Supabase `goals` table select
  final List<Goal> _goals = [
    Goal(id: 'g1', userId: 'u1', name: 'Summer Trip', iconKey: 'plane', colorHex: '#D4537E',
        targetAmount: 2000, currentAmount: 540, targetDate: DateTime(2026, 6, 30), createdAt: DateTime(2026, 1, 1)),
    Goal(id: 'g2', userId: 'u1', name: 'New Laptop', iconKey: 'laptop', colorHex: '#639922',
        targetAmount: 1500, currentAmount: 875, targetDate: DateTime(2026, 12, 20), createdAt: DateTime(2026, 1, 1)),
    Goal(id: 'g3', userId: 'u1', name: 'Emergency Fund', iconKey: 'shield', colorHex: '#BA7517',
        targetAmount: 5000, currentAmount: 1000, targetDate: DateTime(2027, 3, 1), createdAt: DateTime(2026, 1, 1)),
  ];

  @override
  void initState() {
    super.initState();
    // TODO: fetch goals for current user on screen load
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      title: 'My Goals',
      onBackPress: () => Navigator.maybePop(context),
      headerSummaryCard: GoalSummaryCard(goals: _goals),
      bodyChildren: const [
        // Goal list and add-goal entry point go here.
        // Each will live in its own file under utils/goals/ for reuse.
      ],
    );
  }
}
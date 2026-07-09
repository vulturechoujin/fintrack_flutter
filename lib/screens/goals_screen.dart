import 'package:flutter/material.dart';
import 'package:fintrack_flutter/utils/goals/base_model.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
import 'package:fintrack_flutter/utils/goals/goal_summary_card.dart';
import 'package:fintrack_flutter/utils/goals/goal_row_card.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  // TODO: Replace with GET /goals (FastAPI) or Supabase `goals` table select
  final List<Goal> _goals = [
    Goal(id: 'g1', userId: 'u1', name: 'Summer Trip', colorHex: '#D4537E',
        targetAmount: 2000, currentAmount: 540, targetDate: DateTime(2026, 6, 30), createdAt: DateTime(2026, 1, 1)),
    Goal(id: 'g2', userId: 'u1', name: 'New Laptop', colorHex: '#639922',
        targetAmount: 1500, currentAmount: 875, targetDate: DateTime(2026, 12, 20), createdAt: DateTime(2026, 1, 1)),
    Goal(id: 'g3', userId: 'u1', name: 'Emergency Fund', colorHex: '#BA7517',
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
      bodyChildren: [
        if (_goals.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
              child: Text(
                'No goals yet — tap add to create one',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
          )
        else
          for (final goal in _goals) ...[
            GoalCard(
              goal: goal,
              onTap: () {
                // TODO: navigate to goal detail screen
              },
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}
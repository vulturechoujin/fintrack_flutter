import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fintrack_flutter/state_object/cash_state.dart';
import 'package:fintrack_flutter/state_object/goal_state.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
import 'package:fintrack_flutter/utils/goals/goal_summary_card.dart';
import 'package:fintrack_flutter/utils/goals/goal_row_card.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer2<CashState, GoalState>(
        builder: (context, cashState, goalState, child) {
          final goals = goalState.listOfGoals;
          return BaseScreenLayout(
            title: 'Goals',
            onBackPress: () => Navigator.maybePop(context),
            currentTabIndex: 4, // NEW: Show bottom nav bar with "Goals" selected
            headerSummaryCard: GoalSummaryCard(goals: goals, balance: cashState.balance),
            bodyChildren: [
              GestureDetector(
                onTap: () => goalState.openCreateGoalModal(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha:0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, size: 18, color: Colors.black87),
                      SizedBox(width: 6),
                      Text(
                        'Add Goal',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ),
              if (goalState.isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (goals.isEmpty)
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
                for (final goal in goals) ...[
                  GoalCard(
                    goal: goal,
                    onTap: () => goalState.openCreateGoalModal(context, goal: goal),
                    onAddMoney: (amount) => goalState.handleAddMoney(context, goal.goalId!, amount),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          );
        },
      );
  }
}
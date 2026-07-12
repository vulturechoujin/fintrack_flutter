import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fintrack_flutter/state_object/cash_state.dart';
import 'package:fintrack_flutter/utils/goals/base_model.dart';
import 'package:fintrack_flutter/utils/base_screen.dart';
import 'package:fintrack_flutter/utils/goals/goal_summary_card.dart';
import 'package:fintrack_flutter/utils/goals/goal_row_card.dart';
import 'package:fintrack_flutter/utils/goals/create_goal_modal.dart';
import 'package:fintrack_flutter/utils/goals/add_money.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  // TODO: Replace with GET /goals (FastAPI) or Supabase select, parsed via Goal.fromJson
  List<Goal> _goals = [
    Goal(id: 'g1', userId: 'u1', name: 'Summer Trip', colorHex: '#D4537E',
        targetAmount: 2000, currentAmount: 540, targetDate: DateTime(2026, 6, 30), createdAt: DateTime(2026, 1, 1)),
    Goal(id: 'g2', userId: 'u1', name: 'New Laptop', colorHex: '#639922',
        targetAmount: 1500, currentAmount: 875, targetDate: DateTime(2026, 12, 20), createdAt: DateTime(2026, 1, 1)),
    Goal(id: 'g3', userId: 'u1', name: 'Emergency Fund', colorHex: '#BA7517',
        targetAmount: 5000, currentAmount: 1000, targetDate: DateTime(2027, 3, 1), createdAt: DateTime(2026, 1, 1)),
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // TODO: fetch goals for current user on screen load, set _isLoading while in flight
  }

  void _handleAddMoney(String goalId, double amount) async {
    final balance = context.read<CashState>().balance;
    final currentTotalSaved = _goals.fold(0.0, (sum, g) => sum + g.currentAmount);

    if (currentTotalSaved + amount > balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('That would put your total saved over your account balance.')),
      );
      return;
    }

    final previousGoals = _goals;
    setState(() {
      _goals = _goals.map((g) {
        if (g.id != goalId) return g;
        return g.copyWith(currentAmount: g.currentAmount + amount);
      }).toList();
    });

    try {
      // TODO: PATCH /goals/{goalId}/contribute, body {amount}
    } catch (e) {
      setState(() => _goals = previousGoals);
      // TODO: show error, contribution wasn't saved
    }
  }

  void _handleSaveGoal(Goal draft) async {
    final isEditing = _goals.any((g) => g.id == draft.id);
    final previousGoals = _goals;

    if (isEditing) {
      setState(() {
        _goals = _goals.map((g) => g.id == draft.id ? draft : g).toList();
      });
      try {
        // TODO: PATCH /goals/{goalId}, body = updated fields (excl. current_amount)
      } catch (e) {
        setState(() => _goals = previousGoals);
        // TODO: show error, edit wasn't saved
      }
    } else {
      final tempGoal = Goal(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // temp local id
        userId: 'u1', // TODO: use real current user id
        name: draft.name,
        colorHex: draft.colorHex,
        targetAmount: draft.targetAmount,
        currentAmount: draft.currentAmount,
        targetDate: draft.targetDate,
        createdAt: DateTime.now(),
      );
      setState(() => _goals = [..._goals, tempGoal]);

      try {
        // TODO: POST /goals, then replace tempGoal with the server's created goal (real id)
      } catch (e) {
        setState(() => _goals = _goals.where((g) => g.id != tempGoal.id).toList());
        // TODO: show error, goal wasn't created
      }
    }
  }

  void _handleDeleteGoal(String goalId) async {
    final previousGoals = _goals;
    setState(() {
      _goals = _goals.where((g) => g.id != goalId).toList();
    });

    try {
      // TODO: DELETE /goals/{goalId} — should not touch balance/transactions
    } catch (e) {
      setState(() => _goals = previousGoals);
      // TODO: show error, delete wasn't saved
    }
  }

  void _openCreateGoalModal({Goal? goal}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: goal == null ? 'New Goal' : 'Edit Goal',
      barrierColor: Colors.transparent, // handled by the modal's own BackdropFilter
      pageBuilder: (_, __, ___) => CreateGoalModal(
        goal: goal,
        usedColors: _goals.map((g) => g.colorHex).toList(),
        onSave: _handleSaveGoal,
        onDelete: _handleDeleteGoal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CashState>(
      builder: (context, cashState, child) {
        return BaseScreenLayout(
          title: 'My Goals',
          onBackPress: () => Navigator.maybePop(context),
          headerSummaryCard: GoalSummaryCard(goals: _goals, balance: cashState.balance),
          bodyChildren: [
            GestureDetector(
              onTap: _openCreateGoalModal,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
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
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_goals.isEmpty)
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
                  onTap: () => _openCreateGoalModal(goal: goal),
                  onAddMoney: (amount) => _handleAddMoney(goal.id, amount),
                ),
                const SizedBox(height: 12),
              ],
          ],
        );
      },
    );
  }
}
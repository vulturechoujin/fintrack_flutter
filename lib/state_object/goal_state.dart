import 'dart:io';

import 'package:flutter/material.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:fintrack_flutter/state_object/cash_state.dart';
import 'package:fintrack_flutter/utils/goals/base_model.dart';
import 'package:fintrack_flutter/utils/goals/create_goal_modal.dart';
import 'package:provider/provider.dart';

Future<List<Goal>> getGoal() async {
  try {
    final listOfGoalInJson = await BaseClient().get('/goal');
    if (listOfGoalInJson == null) {
      throw HttpException('No response received');
    }

    return listOfGoalInJson
        .map((item) => Goal.fromJson(item as Map<String, dynamic>))
        .toList();
  } catch (e) {
    debugPrint('Failed to load goals: $e');
    return [];
  }
}

class GoalState extends ChangeNotifier {
  bool isLoading = false;
  List<Goal> listOfGoals = [];

  Future<void> loadGoal() async {
    isLoading = true;
    notifyListeners();

    try {
      listOfGoals = await getGoal();
    } catch (e) {
      listOfGoals = [];
      debugPrint('Error loading goals: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> init() async => loadGoal();

  Future<void> refresh() async => loadGoal();

  Future<void> handleAddMoney(BuildContext context, String goalId, double amount) async {
    final balance = context.read<CashState>().balance;
    final currentTotalSaved = listOfGoals.fold(0.0, (sum, g) => sum + g.currentAmount);

    if (currentTotalSaved + amount > balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('That would put your total saved over your account balance.')),
      );
      return;
    }

    final previousGoals = List<Goal>.from(listOfGoals);
    listOfGoals = listOfGoals.map((g) {
      if (g.goalId != goalId) return g;
      return g.copyWith(currentAmount: g.currentAmount + amount);
    }).toList();
    notifyListeners();

    try {
      // TODO: PATCH /goals/{goalId}/contribute, body {amount}
    } catch (e) {
      listOfGoals = previousGoals;
      notifyListeners();
      // TODO: show error, contribution wasn't saved
    }
  }

  Future<void> handleSaveGoal(Goal draft) async {
    final isEditing = listOfGoals.any((g) => g.goalId == draft.goalId);
    final previousGoals = List<Goal>.from(listOfGoals);

    if (isEditing) {
      listOfGoals = listOfGoals.map((g) => g.goalId == draft.goalId ? draft : g).toList();
      notifyListeners();
      try {
        // TODO: PATCH /goals/{goalId}, body = updated fields (excl. current_amount)
      } catch (e) {
        listOfGoals = previousGoals;
        notifyListeners();
        // TODO: show error, edit wasn't saved
      }
    } else {
      final tempGoal = Goal(
        goalId: DateTime.now().millisecondsSinceEpoch.toString(),
        appAccountId: 'u1',
        goalName: draft.goalName,
        colorHex: draft.colorHex,
        targetAmount: draft.targetAmount,
        currentAmount: draft.currentAmount,
        targetDate: draft.targetDate,
        goalCreatedAt: DateTime.now(),
      );
      listOfGoals = [...listOfGoals, tempGoal];
      notifyListeners();

      try {
        // TODO: POST /goals, then replace tempGoal with the server's created goal (real id)
      } catch (e) {
        listOfGoals = listOfGoals.where((g) => g.goalId != tempGoal.goalId).toList();
        notifyListeners();
        // TODO: show error, goal wasn't created
      }
    }
  }

  Future<void> handleDeleteGoal(String goalId) async {
    final previousGoals = List<Goal>.from(listOfGoals);
    listOfGoals = listOfGoals.where((g) => g.goalId != goalId).toList();
    notifyListeners();

    try {
      // TODO: DELETE /goals/{goalId} — should not touch balance/transactions
    } catch (e) {
      listOfGoals = previousGoals;
      notifyListeners();
      // TODO: show error, delete wasn't saved
    }
  }

  void openCreateGoalModal(BuildContext context, {Goal? goal}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: goal == null ? 'New Goal' : 'Edit Goal',
      barrierColor: Colors.transparent,
      pageBuilder: (_, __, ___) => CreateGoalModal(
        goal: goal,
        usedColors: listOfGoals.map((g) => g.colorHex).toList(),
        onSave: handleSaveGoal,
        onDelete: handleDeleteGoal,
      ),
    );
  }
}

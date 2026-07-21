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
      BaseClient().patch('/v1/goals/$goalId', {'amount':amount});
    } catch (e) {
      listOfGoals = previousGoals;
      notifyListeners();
      print(e);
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
        BaseClient().post('/v1/goals',tempGoal);
      } catch (e) {
        listOfGoals = listOfGoals.where((g) => g.goalId != tempGoal.goalId).toList();
        notifyListeners();
      }
    }
  }

  Future<void> handleDeleteGoal(String goalId) async {
    final previousGoals = List<Goal>.from(listOfGoals);
    listOfGoals = listOfGoals.where((g) => g.goalId != goalId).toList();
    notifyListeners();

    try {
      BaseClient().delete('goals/$goalId');
    } catch (e) {
      listOfGoals = previousGoals;
      notifyListeners();
      print(e);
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

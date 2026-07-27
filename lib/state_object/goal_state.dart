import 'dart:convert';
import 'dart:io';

import 'package:fintrack_flutter/base_class.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_flutter/service/base_client.dart';
import 'package:fintrack_flutter/state_object/cash_state.dart';
import 'package:fintrack_flutter/utils/goals/create_goal_modal.dart';
import 'package:provider/provider.dart';

Future<dynamic> getGoal() async {
    var  response = await BaseClient().get('/goals').catchError((err){
      throw err;
    });
    if (response == null) {
      throw HttpException('No response received');
    }
    var listOfGoalInJson = jsonDecode(response) as List<dynamic>;
    var listOfGoals = listOfGoalInJson.map((json)=>Goal.fromJson(json)).toList();
    return listOfGoals;
}

class GoalState extends ChangeNotifier {
  bool isLoading = false;
  List<Goal> listOfGoals = [];

  Future<void> loadGoal() async {
    isLoading = true;
    notifyListeners();
    try {
      var response = await getGoal();
      listOfGoals = response;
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
      BaseClient().patch('/goals/$goalId', {'amount':amount});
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
        final existingGoal = listOfGoals.firstWhere((g) => g.goalId == draft.goalId);
        final patchBody = {
          'goalName': existingGoal.goalName,
          'targetAmount': existingGoal.targetAmount,
          'targetDate': existingGoal.targetDate.toIso8601String(),
        };
        await BaseClient().patch('/goals/${draft.goalId}', patchBody);
        await refresh();
      } catch (e) {
        listOfGoals = previousGoals;
        notifyListeners();
      }
    } else {
      final tempGoal = Goal(
        goalName: draft.goalName,
        colorHex: '#155DFC',
        targetAmount: draft.targetAmount,
        currentAmount: draft.currentAmount,
        targetDate: draft.targetDate,
        goalCreatedAt: DateTime.now(),
      );
      listOfGoals = [...listOfGoals, tempGoal];
      notifyListeners();
      try {
        await BaseClient().post('/goals',tempGoal);
        await refresh();
        notifyListeners();
      } catch (e) {
        listOfGoals = listOfGoals.where((g) => g.goalId != tempGoal.goalId).toList();
        notifyListeners();
      }
    }
  }

  Future<void> handleDeleteGoal(String goalId) async {
    final previousGoals = List<Goal>.from(listOfGoals);
    listOfGoals = listOfGoals.where((g) => g.goalId != goalId).toList();
    try {
      await BaseClient().delete('/goals/$goalId');
      await refresh();
      notifyListeners();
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
        usedColors: listOfGoals.map((g) => g.colorHex??'#155DFC').toList(),
        onSave: handleSaveGoal,
        onDelete: handleDeleteGoal,
      ),

    );
  }
}

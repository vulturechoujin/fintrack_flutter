import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';
import 'package:fintrack_flutter/utils/goals/base_model.dart';
import 'package:fintrack_flutter/utils/goals/goal_row_card.dart';
import 'package:fintrack_flutter/screens/goals_screen.dart';

/// Home screen "Goals" preview section — shows the 3 goals with the
/// nearest target date, reusing GoalCard (no onAddMoney passed, so the
/// quick-add icon is hidden here; tapping any card or "See All" opens
/// the full GoalsScreen).
class GoalsPreview extends StatelessWidget {
  final List<Goal> goals;

  const GoalsPreview({super.key, required this.goals});

  @override
  Widget build(BuildContext context) {
    final nearestGoals = [...goals]
      ..sort((a, b) => a.targetDate.compareTo(b.targetDate));
    final preview = nearestGoals.take(3).toList();

    void openGoalsScreen() {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalsScreen()));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Goals',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            GestureDetector(
              onTap: openGoalsScreen,
              child: Text(
                'See All',
                style: AppTextStyles.label.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (preview.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No goals yet',
              style: TextStyle(color: AppColors.textGrey, fontSize: 13),
            ),
          )
        else
          for (final goal in preview) ...[
            GoalCard(
              goal: goal,
              onTap: openGoalsScreen,
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}
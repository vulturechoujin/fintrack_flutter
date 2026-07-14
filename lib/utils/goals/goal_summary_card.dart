import 'package:flutter/material.dart';
import 'package:fintrack_flutter/utils/goals/base_model.dart';
import 'package:fintrack_flutter/utils/blue_header_child_cards.dart';

/// Aggregate "Total Saved" card for the Goals screen header.
/// Progress is shown against the user's actual account balance — not the
/// sum of goal targets — since total saved across goals can never exceed
/// what the user actually has.
class GoalSummaryCard extends StatelessWidget {
  final List<Goal> goals;
  final double balance;

  const GoalSummaryCard({super.key, required this.goals, required this.balance});

  double get _totalSaved =>
      goals.fold(0.0, (sum, g) => sum + g.currentAmount);

  double get _progress =>
      balance <= 0 ? 0 : (_totalSaved / balance).clamp(0, 1);

  double get _unallocated => (balance - _totalSaved).clamp(0, double.infinity);

  @override
  Widget build(BuildContext context) {
    return BlueHeaderChildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.track_changes, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Saved',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '\$${_totalSaved.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 8,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${(_progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            '\$${_unallocated.toStringAsFixed(0)} unallocated of \$${balance.toStringAsFixed(0)} balance',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
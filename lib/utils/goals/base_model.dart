class Goal {
  final String goalId;
  final String appAccountId;
  final String goalName;
  final String colorHex; // e.g. '#155DFC' — stored as string for JSON/Supabase persistence
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;
  final DateTime goalCreatedAt;

  const Goal({
    required this.goalId,
    required this.appAccountId,
    required this.goalName,
    required this.colorHex,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
    required this.goalCreatedAt,
  });

  double get progress =>
      targetAmount <= 0 ? 0 : (currentAmount / targetAmount).clamp(0, 1);

  double get remainingAmount => (targetAmount - currentAmount).clamp(0, double.infinity);

  int get daysRemaining => targetDate.difference(DateTime.now()).inDays;

  /// Suggested monthly contribution to hit targetAmount by targetDate.
  /// Returns null if the target date has already passed.
  double? get suggestedMonthlyContribution {
    final monthsLeft = _monthsBetween(DateTime.now(), targetDate);
    if (monthsLeft <= 0) return null;
    return remainingAmount / monthsLeft;
  }

  int _monthsBetween(DateTime from, DateTime to) {
    return (to.year - from.year) * 12 + (to.month - from.month);
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      goalId: json['goalId'] as String,
      appAccountId: json['appAccountId'] as String,
      goalName: json['goalName'] as String,
      colorHex: json['colorHex'] as String,
      targetAmount: (json['targetAmount'] as num).toDouble(),
      currentAmount: (json['currentAmount'] as num).toDouble(),
      targetDate: DateTime.parse(json['targetDate'] as String),
      goalCreatedAt: DateTime.parse(json['goalCreatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': goalId,
      'user_id': appAccountId,
      'name': goalName,
      'color_hex': colorHex,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'target_date': targetDate.toIso8601String(),
      'created_at': goalCreatedAt.toIso8601String(),
    };
  }

  Goal copyWith({
    String? name,
    String? colorHex,
    double? targetAmount,
    double? currentAmount,
    DateTime? targetDate,
  }) {
    return Goal(
      goalId: goalId,
      appAccountId: appAccountId,
      goalName: name ?? goalName,
      colorHex: colorHex ?? this.colorHex,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      targetDate: targetDate ?? this.targetDate,
      goalCreatedAt: goalCreatedAt
    );
  }
}
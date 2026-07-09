class Goal {
  final String id;
  final String userId;
  final String name;
  final String iconKey; // maps to a Tabler icon via goalIcons, e.g. 'plane', 'laptop'
  final String colorHex; // e.g. '#155DFC' — stored as string for JSON/Supabase persistence
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;
  final DateTime createdAt;

  const Goal({
    required this.id,
    required this.userId,
    required this.name,
    required this.iconKey,
    required this.colorHex,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
    required this.createdAt,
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
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      iconKey: json['icon_key'] as String,
      colorHex: json['color_hex'] as String,
      targetAmount: (json['target_amount'] as num).toDouble(),
      currentAmount: (json['current_amount'] as num).toDouble(),
      targetDate: DateTime.parse(json['target_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'icon_key': iconKey,
      'color_hex': colorHex,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'target_date': targetDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  Goal copyWith({
    String? name,
    String? iconKey,
    String? colorHex,
    double? targetAmount,
    double? currentAmount,
    DateTime? targetDate,
  }) {
    return Goal(
      id: id,
      userId: userId,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      targetDate: targetDate ?? this.targetDate,
      createdAt: createdAt,
    );
  }
}
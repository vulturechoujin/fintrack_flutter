import 'package:json_annotation/json_annotation.dart';
part 'base_class.g.dart';
@JsonSerializable(createJsonSchema: true)
class Transaction {
  final String? transactionId;
  final String? bankAccountId;
  final String? appAccountId;
  final double transferAmount;
  final String currency;
  final String transferDate;
  final String merchantDescription;
  final String category;
  Transaction({this.transactionId,
  this.bankAccountId,
  this.appAccountId,
  required this.transferAmount,
  required this.currency,
  required this.transferDate,
  required this.merchantDescription,
  required this.category,
  });
  factory Transaction.fromJson(Map<String, dynamic> json) => _$TransactionFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionToJson(this);
  static const jsonSchema = _$TransactionJsonSchema;
}

@JsonSerializable(createJsonSchema: true)
class AppAccount {
  final String? appAccountId;
  final String displayName;
  final String googleAccountId;
  final String profilePicture;
  final String createdAt;
  final String linkedAt;
  AppAccount({this.appAccountId,
  required this.displayName,
  required this.googleAccountId, 
  required this.profilePicture,
  required this.createdAt,
  required this.linkedAt});
  factory AppAccount.fromJson(Map<String, dynamic> json) => _$AppAccountFromJson(json);
  Map<String, dynamic> toJson() => _$AppAccountToJson(this);
  static const jsonSchema = _$AppAccountJsonSchema;
}

@JsonSerializable(createJsonSchema: true)
class CategorySummary {
  final String? appAccountId;
  final String category;
  final int numTransactions;
  final String total;
  final String monthOverMonthChange;
  CategorySummary({this.appAccountId,
  required this.category,
  required this.numTransactions,
  required this.total,
  required this.monthOverMonthChange,

});
  factory CategorySummary.fromJson(Map<String, dynamic> json) => _$CategorySummaryFromJson(json);
  Map<String, dynamic> toJson() => _$CategorySummaryToJson(this);
  static const jsonSchema = _$CategorySummaryJsonSchema;
}

@JsonSerializable(createJsonSchema: true)
class Statement {
  final String? statementId;
  final String? bankAccountId;
  final DateTime statementStartDate;
  final DateTime statementEndDate;
  final String openingBalance;
  final String closingBalance;
  final String fileName;
  final DateTime uploadedAt;
  Statement({this.statementId,
  required this.bankAccountId,
  required this.statementStartDate,
  required this.statementEndDate,
  required this.openingBalance,
  required this.closingBalance,
  required this.fileName,
  required this.uploadedAt,
});
  factory Statement.fromJson(Map<String, dynamic> json) => _$StatementFromJson(json);
  Map<String, dynamic> toJson() => _$StatementToJson(this);
  static const jsonSchema = _$StatementJsonSchema;
}

@JsonSerializable(createJsonSchema: true)
class AppNotification{
  final String? notificationId;
  final String? appAccountId;
  final String notificationType;
  final String notificationTitle;
  final String notificationMessage;
  final bool? notificationIsRead;
  final DateTime notificationCreatedAt;
  AppNotification({this.notificationId,
  this.appAccountId,
  required this.notificationType,
  required this.notificationMessage,
  required this.notificationTitle,
  this.notificationIsRead,
  required this.notificationCreatedAt,
});
  factory AppNotification.fromJson(Map<String, dynamic> json) => _$AppNotificationFromJson(json);
  Map<String, dynamic> toJson() => _$AppNotificationToJson(this);
  static const jsonSchema = _$AppNotificationJsonSchema;
}


@JsonSerializable(createJsonSchema: true)
class Goal {
  final String? goalId;
  final String? appAccountId;
  final String goalName;
  final String? colorHex; // e.g. '#155DFC' — stored as string for JSON/Supabase persistence
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;
  final DateTime goalCreatedAt;

  const Goal({
    this.goalId,
    this.appAccountId,
    required this.goalName,
    this.colorHex,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
    required this.goalCreatedAt,
  });
  factory Goal.fromJson(Map<String, dynamic> json) => _$GoalFromJson(json);
  Map<String, dynamic> toJson() => _$GoalToJson(this);
  static const jsonSchema = _$GoalJsonSchema;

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

@JsonSerializable(createJsonSchema: true)
class Insight{
  final String? insightId;
  final String? appAccountId;
  final String category;
  final String insightContent;
  final DateTime insightCreatedAt;
  Insight({this.insightId,
  this.appAccountId,
  required this.category,
  required this.insightContent,
  required this.insightCreatedAt,
});
  factory Insight.fromJson(Map<String, dynamic> json) => _$InsightFromJson(json);
  Map<String, dynamic> toJson() => _$InsightToJson(this);
  static const jsonSchema = _$InsightJsonSchema;
}

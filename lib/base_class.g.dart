// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_class.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Transaction _$TransactionFromJson(Map<String, dynamic> json) => Transaction(
  transactionId: json['transactionId'] as String?,
  bankAccountId: json['bankAccountId'] as String?,
  appAccountId: json['appAccountId'] as String?,
  transferAmount: (json['transferAmount'] as num).toDouble(),
  currency: json['currency'] as String,
  transferDate: json['transferDate'] as String,
  merchantDescription: json['merchantDescription'] as String,
  category: json['category'] as String,
);

Map<String, dynamic> _$TransactionToJson(Transaction instance) =>
    <String, dynamic>{
      'transactionId': instance.transactionId,
      'bankAccountId': instance.bankAccountId,
      'appAccountId': instance.appAccountId,
      'transferAmount': instance.transferAmount,
      'currency': instance.currency,
      'transferDate': instance.transferDate,
      'merchantDescription': instance.merchantDescription,
      'category': instance.category,
    };

const _$TransactionJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'transactionId': {'type': 'string'},
    'bankAccountId': {'type': 'string'},
    'appAccountId': {'type': 'string'},
    'transferAmount': {'type': 'number'},
    'currency': {'type': 'string'},
    'transferDate': {'type': 'string'},
    'merchantDescription': {'type': 'string'},
    'category': {'type': 'string'},
  },
  'required': [
    'transferAmount',
    'currency',
    'transferDate',
    'merchantDescription',
    'category',
  ],
};

AppAccount _$AppAccountFromJson(Map<String, dynamic> json) => AppAccount(
  appAccountId: json['appAccountId'] as String?,
  displayName: json['displayName'] as String,
  googleAccountId: json['googleAccountId'] as String,
  profilePicture: json['profilePicture'] as String,
  createdAt: json['createdAt'] as String,
  linkedAt: json['linkedAt'] as String,
);

Map<String, dynamic> _$AppAccountToJson(AppAccount instance) =>
    <String, dynamic>{
      'appAccountId': instance.appAccountId,
      'displayName': instance.displayName,
      'googleAccountId': instance.googleAccountId,
      'profilePicture': instance.profilePicture,
      'createdAt': instance.createdAt,
      'linkedAt': instance.linkedAt,
    };

const _$AppAccountJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'appAccountId': {'type': 'string'},
    'displayName': {'type': 'string'},
    'googleAccountId': {'type': 'string'},
    'profilePicture': {'type': 'string'},
    'createdAt': {'type': 'string'},
    'linkedAt': {'type': 'string'},
  },
  'required': [
    'displayName',
    'googleAccountId',
    'profilePicture',
    'createdAt',
    'linkedAt',
  ],
};

CategorySummary _$CategorySummaryFromJson(Map<String, dynamic> json) =>
    CategorySummary(
      appAccountId: json['appAccountId'] as String?,
      category: json['category'] as String,
      numTransactions: (json['numTransactions'] as num).toInt(),
      total: json['total'] as String,
      monthOverMonthChange: json['monthOverMonthChange'] as String,
    );

Map<String, dynamic> _$CategorySummaryToJson(CategorySummary instance) =>
    <String, dynamic>{
      'appAccountId': instance.appAccountId,
      'category': instance.category,
      'numTransactions': instance.numTransactions,
      'total': instance.total,
      'monthOverMonthChange': instance.monthOverMonthChange,
    };

const _$CategorySummaryJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'appAccountId': {'type': 'string'},
    'category': {'type': 'string'},
    'numTransactions': {'type': 'integer'},
    'total': {'type': 'string'},
    'monthOverMonthChange': {'type': 'string'},
  },
  'required': ['category', 'numTransactions', 'total', 'monthOverMonthChange'],
};

Statement _$StatementFromJson(Map<String, dynamic> json) => Statement(
  statementId: json['statementId'] as String?,
  bankAccountId: json['bankAccountId'] as String?,
  statementStartDate: DateTime.parse(json['statementStartDate'] as String),
  statementEndDate: DateTime.parse(json['statementEndDate'] as String),
  openingBalance: json['openingBalance'] as String,
  closingBalance: json['closingBalance'] as String,
  fileName: json['fileName'] as String,
  uploadedAt: DateTime.parse(json['uploadedAt'] as String),
);

Map<String, dynamic> _$StatementToJson(Statement instance) => <String, dynamic>{
  'statementId': instance.statementId,
  'bankAccountId': instance.bankAccountId,
  'statementStartDate': instance.statementStartDate.toIso8601String(),
  'statementEndDate': instance.statementEndDate.toIso8601String(),
  'openingBalance': instance.openingBalance,
  'closingBalance': instance.closingBalance,
  'fileName': instance.fileName,
  'uploadedAt': instance.uploadedAt.toIso8601String(),
};

const _$StatementJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'statementId': {'type': 'string'},
    'bankAccountId': {'type': 'string'},
    'statementStartDate': {'type': 'string', 'format': 'date-time'},
    'statementEndDate': {'type': 'string', 'format': 'date-time'},
    'openingBalance': {'type': 'string'},
    'closingBalance': {'type': 'string'},
    'fileName': {'type': 'string'},
    'uploadedAt': {'type': 'string', 'format': 'date-time'},
  },
  'required': [
    'bankAccountId',
    'statementStartDate',
    'statementEndDate',
    'openingBalance',
    'closingBalance',
    'fileName',
    'uploadedAt',
  ],
};

AppNotification _$AppNotificationFromJson(Map<String, dynamic> json) =>
    AppNotification(
      notificationId: json['notificationId'] as String?,
      appAccountId: json['appAccountId'] as String?,
      notificationType: json['notificationType'] as String,
      notificationMessage: json['notificationMessage'] as String,
      notificationTitle: json['notificationTitle'] as String,
      notificationIsRead: json['notificationIsRead'] as bool?,
      notificationCreatedAt: DateTime.parse(
        json['notificationCreatedAt'] as String,
      ),
    );

Map<String, dynamic> _$AppNotificationToJson(AppNotification instance) =>
    <String, dynamic>{
      'notificationId': instance.notificationId,
      'appAccountId': instance.appAccountId,
      'notificationType': instance.notificationType,
      'notificationTitle': instance.notificationTitle,
      'notificationMessage': instance.notificationMessage,
      'notificationIsRead': instance.notificationIsRead,
      'notificationCreatedAt': instance.notificationCreatedAt.toIso8601String(),
    };

const _$AppNotificationJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'notificationId': {'type': 'string'},
    'appAccountId': {'type': 'string'},
    'notificationType': {'type': 'string'},
    'notificationTitle': {'type': 'string'},
    'notificationMessage': {'type': 'string'},
    'notificationIsRead': {'type': 'boolean'},
    'notificationCreatedAt': {'type': 'string', 'format': 'date-time'},
  },
  'required': [
    'notificationType',
    'notificationTitle',
    'notificationMessage',
    'notificationCreatedAt',
  ],
};

Goal _$GoalFromJson(Map<String, dynamic> json) => Goal(
  goalId: json['goalId'] as String?,
  appAccountId: json['appAccountId'] as String?,
  goalName: json['goalName'] as String,
  colorHex: json['colorHex'] as String?,
  targetAmount: (json['targetAmount'] as num).toDouble(),
  currentAmount: (json['currentAmount'] as num).toDouble(),
  targetDate: DateTime.parse(json['targetDate'] as String),
  goalCreatedAt: DateTime.parse(json['goalCreatedAt'] as String),
);

Map<String, dynamic> _$GoalToJson(Goal instance) => <String, dynamic>{
  'goalId': instance.goalId,
  'appAccountId': instance.appAccountId,
  'goalName': instance.goalName,
  'colorHex': instance.colorHex,
  'targetAmount': instance.targetAmount,
  'currentAmount': instance.currentAmount,
  'targetDate': instance.targetDate.toIso8601String(),
  'goalCreatedAt': instance.goalCreatedAt.toIso8601String(),
};

const _$GoalJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'goalId': {'type': 'string'},
    'appAccountId': {'type': 'string'},
    'goalName': {'type': 'string'},
    'colorHex': {'type': 'string'},
    'targetAmount': {'type': 'number'},
    'currentAmount': {'type': 'number'},
    'targetDate': {'type': 'string', 'format': 'date-time'},
    'goalCreatedAt': {'type': 'string', 'format': 'date-time'},
  },
  'required': [
    'goalName',
    'targetAmount',
    'currentAmount',
    'targetDate',
    'goalCreatedAt',
  ],
};

Insight _$InsightFromJson(Map<String, dynamic> json) => Insight(
  insightId: json['insightId'] as String?,
  appAccountId: json['appAccountId'] as String?,
  category: json['category'] as String,
  insightContent: json['insightContent'] as String,
  insightCreatedAt: DateTime.parse(json['insightCreatedAt'] as String),
);

Map<String, dynamic> _$InsightToJson(Insight instance) => <String, dynamic>{
  'insightId': instance.insightId,
  'appAccountId': instance.appAccountId,
  'category': instance.category,
  'insightContent': instance.insightContent,
  'insightCreatedAt': instance.insightCreatedAt.toIso8601String(),
};

const _$InsightJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'insightId': {'type': 'string'},
    'appAccountId': {'type': 'string'},
    'category': {'type': 'string'},
    'insightContent': {'type': 'string'},
    'insightCreatedAt': {'type': 'string', 'format': 'date-time'},
  },
  'required': ['category', 'insightContent', 'insightCreatedAt'],
};

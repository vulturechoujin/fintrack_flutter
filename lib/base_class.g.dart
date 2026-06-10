// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_class.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Transaction _$TransactionFromJson(Map<String, dynamic> json) => Transaction(
  transactionId: json['transactionId'] as String?,
  plaidTransactionId: json['plaidTransactionId'] as String,
  plaidAccountChecking: json['plaidAccountChecking'] as String,
  transferAmount: (json['transferAmount'] as num).toDouble(),
  currency: json['currency'] as String,
  transferDate: json['transferDate'] as String,
  transferType: json['transferType'] as String,
);

Map<String, dynamic> _$TransactionToJson(Transaction instance) =>
    <String, dynamic>{
      'transactionId': instance.transactionId,
      'plaidTransactionId': instance.plaidTransactionId,
      'plaidAccountChecking': instance.plaidAccountChecking,
      'transferAmount': instance.transferAmount,
      'currency': instance.currency,
      'transferDate': instance.transferDate,
      'transferType': instance.transferType,
    };

const _$TransactionJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'transactionId': {'type': 'string'},
    'plaidTransactionId': {'type': 'string'},
    'plaidAccountChecking': {'type': 'string'},
    'transferAmount': {'type': 'number'},
    'currency': {'type': 'string'},
    'transferDate': {'type': 'string'},
    'transferType': {'type': 'string'},
  },
  'required': [
    'plaidTransactionId',
    'plaidAccountChecking',
    'transferAmount',
    'currency',
    'transferDate',
    'transferType',
  ],
};

AppAccount _$AppAccountFromJson(Map<String, dynamic> json) => AppAccount(
  appAccountId: json['appAccountId'] as String?,
  displayName: json['displayName'] as String,
  googleAccountId: json['googleAccountId'] as String,
  profilePicture: (json['profilePicture'] as num).toDouble(),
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
    'profilePicture': {'type': 'number'},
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

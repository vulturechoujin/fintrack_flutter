// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_class.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Transaction _$TransactionFromJson(Map<String, dynamic> json) => Transaction(
  transactionId: json['transactionId'] as String?,
  plaidTransactionId: json['plaidTransactionId'] as String,
  plaidAccountChecking: json['plaidAccountChecking'] as String,
  appAccountId: json['appAccountId'] as String,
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
      'appAccountId': instance.appAccountId,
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
    'appAccountId': {'type': 'string'},
    'transferAmount': {'type': 'number'},
    'currency': {'type': 'string'},
    'transferDate': {'type': 'string'},
    'transferType': {'type': 'string'},
  },
  'required': [
    'plaidTransactionId',
    'plaidAccountChecking',
    'appAccountId',
    'transferAmount',
    'currency',
    'transferDate',
    'transferType',
  ],
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_class.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Transaction _$TransactionFromJson(Map<String, dynamic> json) => Transaction(
  transactionId: json['transactionId'] as String,
  plaidAccountId: json['plaidAccountId'] as String,
  appAccountId: json['appAccountId'] as String,
  transferAmount: (json['transferAmount'] as num).toDouble(),
  currency: json['currency'] as String,
  transferDate: _fromJson(json['transferDate'] as String),
  transferType: json['transferType'] as String,
);

Map<String, dynamic> _$TransactionToJson(Transaction instance) =>
    <String, dynamic>{
      'transactionId': instance.transactionId,
      'plaidAccountId': instance.plaidAccountId,
      'appAccountId': instance.appAccountId,
      'transferAmount': instance.transferAmount,
      'currency': instance.currency,
      'transferDate': _toJson(instance.transferDate),
      'transferType': instance.transferType,
    };

const _$TransactionJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'transactionId': {'type': 'string'},
    'plaidAccountId': {'type': 'string'},
    'appAccountId': {'type': 'string'},
    'transferAmount': {'type': 'number'},
    'currency': {'type': 'string'},
    'transferDate': {'type': 'string', 'format': 'date-time'},
    'transferType': {'type': 'string'},
  },
  'required': [
    'transactionId',
    'plaidAccountId',
    'appAccountId',
    'transferAmount',
    'currency',
    'transferDate',
    'transferType',
  ],
};

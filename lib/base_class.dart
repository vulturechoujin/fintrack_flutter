import 'package:json_annotation/json_annotation.dart';
part 'base_class.g.dart';
@JsonSerializable(createJsonSchema: true)
class Transaction {
  final String? transactionId;
  final String plaidTransactionId;
  final String plaidAccountChecking;
  final double transferAmount;
  final String currency;
  final String transferDate;
  final String transferType;
  Transaction({this.transactionId,
  required this.plaidTransactionId,
  required this.plaidAccountChecking, 
  required this.transferAmount,
  required this.currency,
  required this.transferDate,
  required this.transferType});
  factory Transaction.fromJson(Map<String, dynamic> json) => _$TransactionFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionToJson(this);
  static const jsonSchema = _$TransactionJsonSchema;
}
@JsonSerializable(createJsonSchema: true)
class AppAccount {
  final String? appAccountId;
  final String displayName;
  final String googleAccountId;
  final double profilePicture;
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
  static const jsonSchema = _$TransactionJsonSchema;
}


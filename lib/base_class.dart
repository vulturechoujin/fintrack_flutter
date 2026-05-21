import 'package:intl/intl.dart';
import 'package:json_annotation/json_annotation.dart';
part 'base_class.g.dart';
final _formatter = DateFormat("EEE, dd MMM yyyy HH:mm:ss 'GMT'");
DateTime _fromJson(String value) =>
    _formatter.parseUtc(value);
String _toJson(DateTime date) =>
    _formatter.format(date.toUtc());
@JsonSerializable(createJsonSchema: true)
class Transaction {
  final String transactionId;
  final String plaidAccountId;
  final String appAccountId;
  final double transferAmount;
  final String currency;
  @JsonKey(fromJson: _fromJson, toJson: _toJson)
  final DateTime transferDate;
  final String transferType;
  Transaction({required this.transactionId, 
  required this.plaidAccountId, 
  required this.appAccountId, 
  required this.transferAmount,
  required this.currency,
  required this.transferDate,
  required this.transferType});
  factory Transaction.fromJson(Map<String, dynamic> json) => _$TransactionFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionToJson(this);
  static const jsonSchema = _$TransactionJsonSchema;
}

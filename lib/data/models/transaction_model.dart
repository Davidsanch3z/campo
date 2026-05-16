import 'package:json_annotation/json_annotation.dart';

part 'transaction_model.g.dart';

@JsonSerializable()
class TransactionModel {
  final String id;
  final String type; // ingreso | gasto
  final String category;
  final double amount;
  final String description;
  final DateTime date;
  final String paymentMethod; // efectivo | transferencia | cheque
  final String? reference;
  final String? registeredBy;

  const TransactionModel({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.description,
    required this.date,
    required this.paymentMethod,
    this.reference,
    this.registeredBy,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) => _$TransactionModelFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionModelToJson(this);
}

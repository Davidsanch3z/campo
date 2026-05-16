import 'package:json_annotation/json_annotation.dart';

part 'health_record_model.g.dart';

@JsonSerializable()
class HealthRecordModel {
  final String id;
  final String type; // vacuna | desparasitación | tratamiento | otro
  final String description;
  final DateTime date;
  final String? product;
  final String? dose;
  final DateTime? nextDueDate;
  final String? appliedBy;

  const HealthRecordModel({
    required this.id,
    required this.type,
    required this.description,
    required this.date,
    this.product,
    this.dose,
    this.nextDueDate,
    this.appliedBy,
  });

  factory HealthRecordModel.fromJson(Map<String, dynamic> json) => _$HealthRecordModelFromJson(json);
  Map<String, dynamic> toJson() => _$HealthRecordModelToJson(this);
}

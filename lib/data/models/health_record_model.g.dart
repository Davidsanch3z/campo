// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_record_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HealthRecordModel _$HealthRecordModelFromJson(Map<String, dynamic> json) =>
    HealthRecordModel(
      id: json['id'] as String,
      type: json['type'] as String,
      description: json['description'] as String,
      date: DateTime.parse(json['date'] as String),
      product: json['product'] as String?,
      dose: json['dose'] as String?,
      nextDueDate: json['nextDueDate'] == null
          ? null
          : DateTime.parse(json['nextDueDate'] as String),
      appliedBy: json['appliedBy'] as String?,
    );

Map<String, dynamic> _$HealthRecordModelToJson(HealthRecordModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'description': instance.description,
      'date': instance.date.toIso8601String(),
      'product': instance.product,
      'dose': instance.dose,
      'nextDueDate': instance.nextDueDate?.toIso8601String(),
      'appliedBy': instance.appliedBy,
    };

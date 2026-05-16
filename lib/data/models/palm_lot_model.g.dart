// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'palm_lot_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PalmLotModel _$PalmLotModelFromJson(Map<String, dynamic> json) => PalmLotModel(
  id: json['id'] as String,
  lotNumber: json['lotNumber'] as String,
  hectares: (json['hectares'] as num).toDouble(),
  plantCount: (json['plantCount'] as num).toInt(),
  variety: json['variety'] as String,
  plantingDate: DateTime.parse(json['plantingDate'] as String),
  status: json['status'] as String,
);

Map<String, dynamic> _$PalmLotModelToJson(PalmLotModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lotNumber': instance.lotNumber,
      'hectares': instance.hectares,
      'plantCount': instance.plantCount,
      'variety': instance.variety,
      'plantingDate': instance.plantingDate.toIso8601String(),
      'status': instance.status,
    };

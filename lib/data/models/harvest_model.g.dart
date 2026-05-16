// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'harvest_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HarvestModel _$HarvestModelFromJson(Map<String, dynamic> json) => HarvestModel(
  id: json['id'] as String,
  date: DateTime.parse(json['date'] as String),
  weightTons: (json['weightTons'] as num).toDouble(),
  pricePerKg: (json['pricePerKg'] as num).toDouble(),
  totalValue: (json['totalValue'] as num).toDouble(),
  destination: json['destination'] as String?,
  registeredBy: json['registeredBy'] as String?,
);

Map<String, dynamic> _$HarvestModelToJson(HarvestModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date.toIso8601String(),
      'weightTons': instance.weightTons,
      'pricePerKg': instance.pricePerKg,
      'totalValue': instance.totalValue,
      'destination': instance.destination,
      'registeredBy': instance.registeredBy,
    };

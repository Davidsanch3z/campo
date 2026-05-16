// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cattle_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CattleModel _$CattleModelFromJson(Map<String, dynamic> json) => CattleModel(
  id: json['id'] as String,
  code: json['code'] as String,
  species: json['species'] as String,
  breed: json['breed'] as String,
  sex: json['sex'] as String,
  birthDate: DateTime.parse(json['birthDate'] as String),
  weight: (json['weight'] as num).toDouble(),
  status: json['status'] as String,
  lote: json['lote'] as String?,
  photoUrl: json['photoUrl'] as String?,
  notes: json['notes'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$CattleModelToJson(CattleModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'species': instance.species,
      'breed': instance.breed,
      'sex': instance.sex,
      'birthDate': instance.birthDate.toIso8601String(),
      'weight': instance.weight,
      'status': instance.status,
      'lote': instance.lote,
      'photoUrl': instance.photoUrl,
      'notes': instance.notes,
      'createdAt': instance.createdAt.toIso8601String(),
    };

import 'package:json_annotation/json_annotation.dart';

part 'cattle_model.g.dart';

@JsonSerializable()
class CattleModel {
  final String id;
  final String code;
  final String species; // bovino | equino | porcino | otro
  final String breed;
  final String sex; // macho | hembra
  final DateTime birthDate;
  final double weight;
  final String status; // activo | vendido | muerto
  final String? lote;
  final String? photoUrl;
  final String? notes;
  final DateTime createdAt;

  const CattleModel({
    required this.id,
    required this.code,
    required this.species,
    required this.breed,
    required this.sex,
    required this.birthDate,
    required this.weight,
    required this.status,
    this.lote,
    this.photoUrl,
    this.notes,
    required this.createdAt,
  });

  factory CattleModel.fromJson(Map<String, dynamic> json) => _$CattleModelFromJson(json);
  Map<String, dynamic> toJson() => _$CattleModelToJson(this);
}

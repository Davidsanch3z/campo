import '../../data/models/cattle_model.dart';

class Cattle {
  final String id;
  final String code;
  final String species;
  final String breed;
  final String sex;
  final DateTime birthDate;
  final double weight;
  final String status;
  final String? lote;
  final String? photoUrl;
  final String? notes;
  final DateTime createdAt;

  const Cattle({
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

  factory Cattle.fromModel(CattleModel m) => Cattle(
        id: m.id,
        code: m.code,
        species: m.species,
        breed: m.breed,
        sex: m.sex,
        birthDate: m.birthDate,
        weight: m.weight,
        status: m.status,
        lote: m.lote,
        photoUrl: m.photoUrl,
        notes: m.notes,
        createdAt: m.createdAt,
      );
}

import 'package:json_annotation/json_annotation.dart';

part 'palm_lot_model.g.dart';

@JsonSerializable()
class PalmLotModel {
  final String id;
  final String lotNumber;
  final double hectares;
  final int plantCount;
  final String variety;
  final DateTime plantingDate;
  final String status; // activo | renovación | descanso

  const PalmLotModel({
    required this.id,
    required this.lotNumber,
    required this.hectares,
    required this.plantCount,
    required this.variety,
    required this.plantingDate,
    required this.status,
  });

  factory PalmLotModel.fromJson(Map<String, dynamic> json) => _$PalmLotModelFromJson(json);
  Map<String, dynamic> toJson() => _$PalmLotModelToJson(this);
}

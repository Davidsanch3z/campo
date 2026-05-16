import 'package:json_annotation/json_annotation.dart';

part 'harvest_model.g.dart';

@JsonSerializable()
class HarvestModel {
  final String id;
  final DateTime date;
  final double weightTons;
  final double pricePerKg;
  final double totalValue;
  final String? destination;
  final String? registeredBy;

  const HarvestModel({
    required this.id,
    required this.date,
    required this.weightTons,
    required this.pricePerKg,
    required this.totalValue,
    this.destination,
    this.registeredBy,
  });

  factory HarvestModel.fromJson(Map<String, dynamic> json) => _$HarvestModelFromJson(json);
  Map<String, dynamic> toJson() => _$HarvestModelToJson(this);
}

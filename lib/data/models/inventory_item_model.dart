import 'package:json_annotation/json_annotation.dart';

part 'inventory_item_model.g.dart';

@JsonSerializable()
class InventoryItemModel {
  final String id;
  final String name;
  final String category; // agroquímico | medicamento | herramienta | combustible | otro
  final String unit; // kg | L | unidad | galon
  final double currentStock;
  final double minStock;
  final String? supplier;
  final DateTime? lastPurchaseDate;
  final double? lastPurchasePrice;

  const InventoryItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.currentStock,
    required this.minStock,
    this.supplier,
    this.lastPurchaseDate,
    this.lastPurchasePrice,
  });

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) => _$InventoryItemModelFromJson(json);
  Map<String, dynamic> toJson() => _$InventoryItemModelToJson(this);
}

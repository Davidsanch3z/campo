import '../../data/models/inventory_item_model.dart';

class InventoryItem {
  final String id;
  final String name;
  final String category;
  final String unit;
  final double currentStock;
  final double minStock;
  final String? supplier;
  final DateTime? lastPurchaseDate;
  final double? lastPurchasePrice;

  const InventoryItem({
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

  factory InventoryItem.fromModel(InventoryItemModel m) => InventoryItem(
        id: m.id,
        name: m.name,
        category: m.category,
        unit: m.unit,
        currentStock: m.currentStock,
        minStock: m.minStock,
        supplier: m.supplier,
        lastPurchaseDate: m.lastPurchaseDate,
        lastPurchasePrice: m.lastPurchasePrice,
      );
}

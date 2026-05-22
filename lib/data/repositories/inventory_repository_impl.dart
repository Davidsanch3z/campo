import 'dart:async';
import 'package:uuid/uuid.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/entities/inventory_item.dart' as domain;
import '../local/database_helper.dart';
import '../sync/sync_service.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final _uuid = const Uuid();
  
  final _itemsStreamController = StreamController<Either<Failure, List<domain.InventoryItem>>>.broadcast();

  InventoryRepositoryImpl();

  void _refreshItems() async {
    try {
      final data = await _dbHelper.queryAll('inventory');
      final list = data.map((d) => domain.InventoryItem(
        id: d['id'] as String,
        name: d['name'] as String,
        category: d['category'] as String,
        unit: d['unit'] as String,
        currentStock: (d['current_stock'] as num).toDouble(),
        minStock: (d['min_stock'] as num).toDouble(),
        supplier: d['supplier'] as String?,
      )).toList();
      _itemsStreamController.add(Right(list));
    } catch (e) {
      _itemsStreamController.add(Left(Failure('Error local: $e')));
    }
  }

  @override
  Stream<Either<Failure, List<domain.InventoryItem>>> watchItems() {
    _refreshItems();
    return _itemsStreamController.stream;
  }

  Map<String, dynamic> _toLocalMap(domain.InventoryItem item) => {
    'id': item.id.isEmpty ? _uuid.v4() : item.id,
    'name': item.name,
    'category': item.category,
    'unit': item.unit,
    'current_stock': item.currentStock,
    'min_stock': item.minStock,
    'supplier': item.supplier,
    'sync_status': 'pending',
    'updated_at': DateTime.now().toIso8601String(),
  };

  @override
  Future<Either<Failure, void>> addItem(domain.InventoryItem item) async {
    try {
      final data = _toLocalMap(item);
      await _dbHelper.insert('inventory', data);
      await _dbHelper.addToSyncQueue('inventory', '/inventory', 'POST', data);
      SyncService().syncPendingChanges();
      _refreshItems();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateItem(domain.InventoryItem item) async {
    try {
      final data = _toLocalMap(item);
      await _dbHelper.update('inventory', data);
      await _dbHelper.addToSyncQueue('inventory', '/inventory/${item.id}', 'PUT', data);
      SyncService().syncPendingChanges();
      _refreshItems();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateStock(String itemId, double delta, String reason) async {
    // TODO: Implementar lógica de stock local
    return const Right(null);
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/entities/inventory_item.dart' as domain;

class InventoryRepositoryImpl implements InventoryRepository {
  final FirebaseFirestore _firestore;

  InventoryRepositoryImpl({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<Either<Failure, List<domain.InventoryItem>>> watchItems() async* {
    await for (final snap in _firestore.collection('inventory').snapshots()) {
      try {
        final list = snap.docs.map((d) {
          final m = d.data();
          return domain.InventoryItem(
            id: d.id,
            name: m['name'] as String? ?? '',
            category: m['category'] as String? ?? '',
            unit: m['unit'] as String? ?? '',
            currentStock: (m['currentStock'] as num?)?.toDouble() ?? 0.0,
            minStock: (m['minStock'] as num?)?.toDouble() ?? 0.0,
            supplier: m['supplier'] as String?,
            lastPurchaseDate: (m['lastPurchaseDate'] as Timestamp?)?.toDate(),
            lastPurchasePrice: (m['lastPurchasePrice'] as num?)?.toDouble(),
          );
        }).toList();
        yield Right(list);
      } catch (e) {
        yield Left(Failure('Error leyendo inventario: ${e.toString()}'));
      }
    }
  }

  Map<String, dynamic> _toMap(domain.InventoryItem item) => {
    'name': item.name,
    'category': item.category,
    'unit': item.unit,
    'currentStock': item.currentStock,
    'minStock': item.minStock,
    'supplier': item.supplier,
    'lastPurchaseDate': item.lastPurchaseDate,
    'lastPurchasePrice': item.lastPurchasePrice,
  };

  @override
  Future<Either<Failure, void>> addItem(domain.InventoryItem item) async {
    try {
      await _firestore.collection('inventory').add(_toMap(item));
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error agregando item: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updateItem(domain.InventoryItem item) async {
    try {
      await _firestore.collection('inventory').doc(item.id).update(_toMap(item));
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error actualizando item: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updateStock(String itemId, double delta, String reason) async {
    final ref = _firestore.collection('inventory').doc(itemId);
    try {
      await _firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) throw Exception('Item no encontrado');
        final current = (snap.data()!['currentStock'] as num?)?.toDouble() ?? 0.0;
        final updated = current + delta;
        tx.update(ref, {'currentStock': updated});
        // Registrar movimiento en subcolección
        tx.set(ref.collection('movements').doc(), {
          'delta': delta,
          'reason': reason,
          'date': DateTime.now(),
        });
      });
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error actualizando stock: ${e.toString()}'));
    }
  }
}

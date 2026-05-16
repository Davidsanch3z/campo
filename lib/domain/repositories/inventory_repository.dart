import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../entities/inventory_item.dart';

abstract class InventoryRepository {
  Stream<Either<Failure, List<InventoryItem>>> watchItems();
  Future<Either<Failure, void>> addItem(InventoryItem item);
  Future<Either<Failure, void>> updateItem(InventoryItem item);
  Future<Either<Failure, void>> updateStock(String itemId, double delta, String reason);
}

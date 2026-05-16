import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../entities/cattle.dart';
import '../entities/health_record.dart';

abstract class CattleRepository {
  Stream<Either<Failure, List<Cattle>>> watchAllCattle();
  Stream<Either<Failure, Cattle>> watchCattle(String id);
  Future<Either<Failure, void>> addCattle(Cattle cattle);
  Future<Either<Failure, void>> updateCattle(Cattle cattle);
  Future<Either<Failure, void>> deleteCattle(String id);

  Stream<Either<Failure, List<HealthRecord>>> watchHealthRecords(String animalId);
  Future<Either<Failure, void>> addHealthRecord(String animalId, HealthRecord record);
}

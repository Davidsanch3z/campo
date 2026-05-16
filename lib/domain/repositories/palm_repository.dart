import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../entities/palm_lot.dart';
import '../entities/harvest.dart';

abstract class PalmRepository {
  Stream<Either<Failure, List<PalmLot>>> watchPalmLots();
  Stream<Either<Failure, PalmLot>> watchPalmLot(String id);
  Future<Either<Failure, void>> addPalmLot(PalmLot lot);
  Future<Either<Failure, void>> updatePalmLot(PalmLot lot);

  Stream<Either<Failure, List<Harvest>>> watchHarvests(String lotId);
  Future<Either<Failure, void>> addHarvest(String lotId, Harvest harvest);
}

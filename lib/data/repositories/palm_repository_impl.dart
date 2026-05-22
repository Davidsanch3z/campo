import 'dart:async';
import 'package:uuid/uuid.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/palm_repository.dart';
import '../../domain/entities/palm_lot.dart' as domain;
import '../../domain/entities/harvest.dart' as harvest;
import '../local/database_helper.dart';

class PalmRepositoryImpl implements PalmRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final _uuid = const Uuid();
  
  final _palmLotsStreamController = StreamController<Either<Failure, List<domain.PalmLot>>>.broadcast();

  PalmRepositoryImpl();

  void _refreshLots() async {
    try {
      final data = await _dbHelper.queryAll('palm_lots');
      final list = data.map((d) => domain.PalmLot(
        id: d['id'] as String,
        lotNumber: d['lot_number'] as String,
        hectares: (d['hectares'] as num).toDouble(),
        plantCount: (d['plant_count'] as num).toInt(),
        variety: d['variety'] as String? ?? '',
        plantingDate: DateTime.parse(d['planting_date'] as String? ?? DateTime.now().toIso8601String()),
        status: d['status'] as String,
      )).toList();
      _palmLotsStreamController.add(Right(list));
    } catch (e) {
      _palmLotsStreamController.add(Left(Failure('Error local: $e')));
    }
  }

  @override
  Stream<Either<Failure, List<domain.PalmLot>>> watchPalmLots() {
    _refreshLots();
    return _palmLotsStreamController.stream;
  }

  @override
  Stream<Either<Failure, domain.PalmLot>> watchPalmLot(String id) async* {
    final db = await _dbHelper.database;
    final res = await db.query('palm_lots', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) {
      yield Left(Failure('Lote no encontrado'));
    } else {
      final d = res.first;
      yield Right(domain.PalmLot(
        id: d['id'] as String,
        lotNumber: d['lot_number'] as String,
        hectares: (d['hectares'] as num).toDouble(),
        plantCount: (d['plant_count'] as num).toInt(),
        variety: d['variety'] as String? ?? '',
        plantingDate: DateTime.parse(d['planting_date'] as String? ?? DateTime.now().toIso8601String()),
        status: d['status'] as String,
      ));
    }
  }

  Map<String, dynamic> _toLocalMap(domain.PalmLot lot) => {
    'id': lot.id.isEmpty ? _uuid.v4() : lot.id,
    'lot_number': lot.lotNumber,
    'hectares': lot.hectares,
    'plant_count': lot.plantCount,
    'variety': lot.variety,
    'planting_date': lot.plantingDate.toIso8601String(),
    'status': lot.status,
    'sync_status': 'pending',
    'updated_at': DateTime.now().toIso8601String(),
  };

  @override
  Future<Either<Failure, void>> addPalmLot(domain.PalmLot lot) async {
    try {
      final data = _toLocalMap(lot);
      await _dbHelper.insert('palm_lots', data);
      await _dbHelper.addToSyncQueue('palm_lots', '/palm/lots', 'POST', data);
      _refreshLots();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updatePalmLot(domain.PalmLot lot) async {
    try {
      final data = _toLocalMap(lot);
      await _dbHelper.update('palm_lots', data);
      await _dbHelper.addToSyncQueue('palm_lots', '/palm/lots/${lot.id}', 'PUT', data);
      _refreshLots();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  @override
  Stream<Either<Failure, List<harvest.Harvest>>> watchHarvests(String lotId) async* {
    yield const Right([]); // TODO: Implementar tabla harvests
  }

  @override
  Future<Either<Failure, void>> addHarvest(String lotId, harvest.Harvest harvestRecord) async {
    return const Right(null);
  }
}

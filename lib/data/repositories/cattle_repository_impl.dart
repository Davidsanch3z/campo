import 'dart:async';
import 'package:uuid/uuid.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/cattle_repository.dart';
import '../../domain/entities/cattle.dart' as domain;
import '../../domain/entities/health_record.dart' as hr;
import '../local/database_helper.dart';
import '../sync/sync_service.dart';

class CattleRepositoryImpl implements CattleRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final _uuid = const Uuid();

  // Controller para simular streams reactivos desde SQLite
  final _cattleStreamController = StreamController<Either<Failure, List<domain.Cattle>>>.broadcast();

  CattleRepositoryImpl();

  void _refreshCattle() async {
    try {
      final data = await _dbHelper.queryAll('cattle');
      final list = data.map((d) => domain.Cattle(
        id: d['id'] as String,
        code: d['code'] as String,
        species: d['species'] as String,
        breed: d['breed'] as String,
        sex: d['sex'] as String,
        birthDate: DateTime.parse(d['birth_date'] as String),
        weight: (d['weight'] as num).toDouble(),
        status: d['status'] as String,
        lote: d['lot'] as String?,
        photoUrl: d['photo_url'] as String?,
        notes: d['notes'] as String?,
        createdAt: DateTime.parse(d['updated_at'] as String),
      )).toList();
      _cattleStreamController.add(Right(list));
    } catch (e) {
      _cattleStreamController.add(Left(Failure('Error al leer de base de datos local: $e')));
    }
  }

  @override
  Stream<Either<Failure, List<domain.Cattle>>> watchAllCattle() {
    _refreshCattle();
    return _cattleStreamController.stream;
  }

  @override
  Stream<Either<Failure, domain.Cattle>> watchCattle(String id) async* {
    final db = await _dbHelper.database;
    final res = await db.query('cattle', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) {
      yield Left(Failure('Animal no encontrado'));
    } else {
      final d = res.first;
      yield Right(domain.Cattle(
        id: d['id'] as String,
        code: d['code'] as String,
        species: d['species'] as String,
        breed: d['breed'] as String,
        sex: d['sex'] as String,
        birthDate: DateTime.parse(d['birth_date'] as String),
        weight: (d['weight'] as num).toDouble(),
        status: d['status'] as String,
        lote: d['lot'] as String?,
        photoUrl: d['photo_url'] as String?,
        notes: d['notes'] as String?,
        createdAt: DateTime.parse(d['updated_at'] as String),
      ));
    }
  }

  Map<String, dynamic> _toLocalMap(domain.Cattle cattle) => {
    'id': cattle.id.isEmpty ? _uuid.v4() : cattle.id,
    'code': cattle.code,
    'species': cattle.species,
    'breed': cattle.breed,
    'sex': cattle.sex,
    'birth_date': cattle.birthDate.toIso8601String(),
    'weight': cattle.weight,
    'status': cattle.status,
    'lot': cattle.lote,
    'photo_url': cattle.photoUrl,
    'notes': cattle.notes,
    'sync_status': 'pending',
    'updated_at': DateTime.now().toIso8601String(),
  };

  @override
  Future<Either<Failure, void>> addCattle(domain.Cattle cattle) async {
    try {
      final data = _toLocalMap(cattle);
      await _dbHelper.insert('cattle', data);
      
      // Agregar a la cola de sincronización
      await _dbHelper.addToSyncQueue('cattle', '/cattle', 'POST', data);
      
      // Intentar sincronizar de inmediato
      SyncService().syncPendingChanges();
      
      _refreshCattle();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateCattle(domain.Cattle cattle) async {
    try {
      final data = _toLocalMap(cattle);
      await _dbHelper.update('cattle', data);
      
      await _dbHelper.addToSyncQueue('cattle', '/cattle/${cattle.id}', 'PUT', data);
      
      _refreshCattle();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCattle(String id) async {
    try {
      await _dbHelper.delete('cattle', id);
      await _dbHelper.addToSyncQueue('cattle', '/cattle/$id', 'DELETE', {'id': id});
      _refreshCattle();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  // Métodos simplificados para este ejemplo
  @override
  Stream<Either<Failure, List<hr.HealthRecord>>> watchHealthRecords(String animalId) async* {
    yield const Right([]); // TODO: Implementar tabla health_records
  }

  @override
  Future<Either<Failure, void>> addHealthRecord(String animalId, hr.HealthRecord record) async {
    return const Right(null);
  }
}

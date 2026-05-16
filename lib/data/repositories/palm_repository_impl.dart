import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/palm_repository.dart';
import '../../domain/entities/palm_lot.dart' as domain;
import '../../domain/entities/harvest.dart' as harvest;

class PalmRepositoryImpl implements PalmRepository {
  final FirebaseFirestore _firestore;

  PalmRepositoryImpl({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<Either<Failure, List<domain.PalmLot>>> watchPalmLots() async* {
    await for (final snap in _firestore.collection('palm_lots').snapshots()) {
      try {
        final list = snap.docs.map((d) {
          final m = d.data();
          return domain.PalmLot(
            id: d.id,
            lotNumber: m['lotNumber'] as String? ?? '',
            hectares: (m['hectares'] as num?)?.toDouble() ?? 0.0,
            plantCount: (m['plantCount'] as num?)?.toInt() ?? 0,
            variety: m['variety'] as String? ?? '',
            plantingDate: (m['plantingDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
            status: m['status'] as String? ?? 'activo',
          );
        }).toList();
        yield Right(list);
      } catch (e) {
        yield Left(Failure('Error leyendo lotes de palma: ${e.toString()}'));
      }
    }
  }

  @override
  Stream<Either<Failure, domain.PalmLot>> watchPalmLot(String id) async* {
    await for (final snap in _firestore.collection('palm_lots').doc(id).snapshots()) {
      try {
        if (!snap.exists) {
          yield Left(Failure('Lote no encontrado'));
        } else {
          final m = snap.data()!;
          yield Right(domain.PalmLot(
            id: snap.id,
            lotNumber: m['lotNumber'] as String? ?? '',
            hectares: (m['hectares'] as num?)?.toDouble() ?? 0.0,
            plantCount: (m['plantCount'] as num?)?.toInt() ?? 0,
            variety: m['variety'] as String? ?? '',
            plantingDate: (m['plantingDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
            status: m['status'] as String? ?? 'activo',
          ));
        }
      } catch (e) {
        yield Left(Failure('Error en watchPalmLot: ${e.toString()}'));
      }
    }
  }

  Map<String, dynamic> _toMap(domain.PalmLot lot) => {
    'lotNumber': lot.lotNumber,
    'hectares': lot.hectares,
    'plantCount': lot.plantCount,
    'variety': lot.variety,
    'plantingDate': lot.plantingDate,
    'status': lot.status,
  };

  @override
  Future<Either<Failure, void>> addPalmLot(domain.PalmLot lot) async {
    try {
      await _firestore.collection('palm_lots').add(_toMap(lot));
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error agregando lote: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updatePalmLot(domain.PalmLot lot) async {
    try {
      await _firestore.collection('palm_lots').doc(lot.id).update(_toMap(lot));
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error actualizando lote: ${e.toString()}'));
    }
  }

  @override
  Stream<Either<Failure, List<harvest.Harvest>>> watchHarvests(String lotId) async* {
    await for (final snap in _firestore.collection('palm_lots').doc(lotId).collection('harvests').orderBy('date', descending: true).snapshots()) {
      try {
        final list = snap.docs.map((d) {
          final m = d.data();
          return harvest.Harvest(
            id: d.id,
            date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
            weightTons: (m['weightTons'] as num?)?.toDouble() ?? 0.0,
            pricePerKg: (m['pricePerKg'] as num?)?.toDouble() ?? 0.0,
            totalValue: (m['totalValue'] as num?)?.toDouble() ?? 0.0,
            destination: m['destination'] as String?,
            registeredBy: m['registeredBy'] as String?,
          );
        }).toList();
        yield Right(list);
      } catch (e) {
        yield Left(Failure('Error leyendo cosechas: ${e.toString()}'));
      }
    }
  }

  @override
  Future<Either<Failure, void>> addHarvest(String lotId, harvest.Harvest harvest) async {
    try {
      await _firestore.collection('palm_lots').doc(lotId).collection('harvests').add({
        'date': harvest.date,
        'weightTons': harvest.weightTons,
        'pricePerKg': harvest.pricePerKg,
        'totalValue': harvest.totalValue,
        'destination': harvest.destination,
        'registeredBy': harvest.registeredBy,
      });
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error agregando cosecha: ${e.toString()}'));
    }
  }
}

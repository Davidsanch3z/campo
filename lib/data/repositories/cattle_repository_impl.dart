import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/cattle_repository.dart';
import '../../domain/entities/cattle.dart' as domain;
import '../../domain/entities/health_record.dart' as hr;

class CattleRepositoryImpl implements CattleRepository {
  final FirebaseFirestore _firestore;

  CattleRepositoryImpl({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  domain.Cattle _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return domain.Cattle(
      id: doc.id,
      code: d['code'] as String? ?? '',
      species: d['species'] as String? ?? '',
      breed: d['breed'] as String? ?? '',
      sex: d['sex'] as String? ?? '',
      birthDate: (d['birthDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      weight: (d['weight'] as num?)?.toDouble() ?? 0.0,
      status: d['status'] as String? ?? 'activo',
      lote: d['lote'] as String?,
      photoUrl: d['photoUrl'] as String?,
      notes: d['notes'] as String?,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  @override
  Stream<Either<Failure, List<domain.Cattle>>> watchAllCattle() async* {
    await for (final snap in _firestore.collection('cattle').snapshots()) {
      try {
        final list = snap.docs.map((d) {
          final map = d.data() as Map<String, dynamic>;
          return domain.Cattle(
            id: d.id,
            code: map['code'] as String? ?? '',
            species: map['species'] as String? ?? '',
            breed: map['breed'] as String? ?? '',
            sex: map['sex'] as String? ?? '',
            birthDate: (map['birthDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
            weight: (map['weight'] as num?)?.toDouble() ?? 0.0,
            status: map['status'] as String? ?? 'activo',
            lote: map['lote'] as String?,
            photoUrl: map['photoUrl'] as String?,
            notes: map['notes'] as String?,
            createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          );
        }).toList();
        yield Right(list);
      } catch (e) {
        yield Left(Failure('Error leyendo ganado: ${e.toString()}'));
      }
    }
  }

  @override
  Stream<Either<Failure, domain.Cattle>> watchCattle(String id) async* {
    await for (final snap in _firestore.collection('cattle').doc(id).snapshots()) {
      try {
        if (!snap.exists) {
          yield Left(Failure('Animal no encontrado'));
        } else {
          // Convertir manualmente
          final d = snap.data()!;
          final cattle = domain.Cattle(
            id: snap.id,
            code: d['code'] as String? ?? '',
            species: d['species'] as String? ?? '',
            breed: d['breed'] as String? ?? '',
            sex: d['sex'] as String? ?? '',
            birthDate: (d['birthDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
            weight: (d['weight'] as num?)?.toDouble() ?? 0.0,
            status: d['status'] as String? ?? 'activo',
            lote: d['lote'] as String?,
            photoUrl: d['photoUrl'] as String?,
            notes: d['notes'] as String?,
            createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          );
          yield Right(cattle);
        }
      } catch (e) {
        yield Left(Failure('Error en watchCattle: ${e.toString()}'));
      }
    }
  }

  Map<String, dynamic> _toMap(domain.Cattle cattle) => {
    'code': cattle.code,
    'species': cattle.species,
    'breed': cattle.breed,
    'sex': cattle.sex,
    'birthDate': cattle.birthDate,
    'weight': cattle.weight,
    'status': cattle.status,
    'lote': cattle.lote,
    'photoUrl': cattle.photoUrl,
    'notes': cattle.notes,
    'createdAt': cattle.createdAt,
  };

  @override
  Future<Either<Failure, void>> addCattle(domain.Cattle cattle) async {
    try {
      await _firestore.collection('cattle').add(_toMap(cattle));
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error agregando animal: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updateCattle(domain.Cattle cattle) async {
    try {
      await _firestore.collection('cattle').doc(cattle.id).update(_toMap(cattle));
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error actualizando animal: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCattle(String id) async {
    try {
      await _firestore.collection('cattle').doc(id).delete();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error eliminando animal: ${e.toString()}'));
    }
  }

  @override
  Stream<Either<Failure, List<hr.HealthRecord>>> watchHealthRecords(String animalId) async* {
    await for (final snap in _firestore.collection('cattle').doc(animalId).collection('health_records').orderBy('date', descending: true).snapshots()) {
      try {
        final list = snap.docs.map((d) {
          final m = d.data();
          return hr.HealthRecord(
            id: d.id,
            type: m['type'] as String? ?? '',
            description: m['description'] as String? ?? '',
            date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
            product: m['product'] as String?,
            dose: m['dose'] as String?,
            nextDueDate: (m['nextDueDate'] as Timestamp?)?.toDate(),
            appliedBy: m['appliedBy'] as String?,
          );
        }).toList();
        yield Right(list);
      } catch (e) {
        yield Left(Failure('Error leyendo historial de salud: ${e.toString()}'));
      }
    }
  }

  @override
  Future<Either<Failure, void>> addHealthRecord(String animalId, hr.HealthRecord record) async {
    try {
      await _firestore.collection('cattle').doc(animalId).collection('health_records').add({
        'type': record.type,
        'description': record.description,
        'date': record.date,
        'product': record.product,
        'dose': record.dose,
        'nextDueDate': record.nextDueDate,
        'appliedBy': record.appliedBy,
      });
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error agregando registro de salud: ${e.toString()}'));
    }
  }
}

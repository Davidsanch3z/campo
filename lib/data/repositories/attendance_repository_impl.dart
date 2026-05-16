import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/entities/attendance.dart' as domain;

class AttendanceRepositoryImpl implements AttendanceRepository {
  final FirebaseFirestore _firestore;

  AttendanceRepositoryImpl({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<Either<Failure, List<domain.Attendance>>> watchAttendanceForWorker(String workerId, {DateTime? from, DateTime? to}) async* {
    try {
      Query<Map<String, dynamic>> q = _firestore.collection('attendance').where('workerId', isEqualTo: workerId);
      if (from != null) q = q.where('date', isGreaterThanOrEqualTo: from);
      if (to != null) q = q.where('date', isLessThanOrEqualTo: to);
      await for (final snap in q.orderBy('date', descending: true).snapshots()) {
        final list = snap.docs.map((d) {
          final m = d.data();
          return domain.Attendance(
            id: d.id,
            workerId: m['workerId'] as String? ?? '',
            date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
            checkIn: (m['checkIn'] as Timestamp?)?.toDate(),
            checkOut: (m['checkOut'] as Timestamp?)?.toDate(),
            hoursWorked: (m['hoursWorked'] as num?)?.toDouble(),
            overtime: (m['overtime'] as num?)?.toDouble(),
            status: m['status'] as String? ?? 'presente',
          );
        }).toList();
        yield Right(list);
      }
    } catch (e) {
      yield Left(Failure('Error leyendo asistencia: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> checkIn(String workerId) async {
    try {
      final now = DateTime.now();
      await _firestore.collection('attendance').add({
        'workerId': workerId,
        'date': DateTime(now.year, now.month, now.day),
        'checkIn': now,
        'checkOut': null,
        'hoursWorked': null,
        'overtime': null,
        'status': 'presente',
      });
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error registrando entrada: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> checkOut(String workerId) async {
    try {
      final now = DateTime.now();
      // Buscar registro de hoy sin checkOut
      final today = DateTime(now.year, now.month, now.day);
      final snap = await _firestore.collection('attendance').where('workerId', isEqualTo: workerId).where('date', isEqualTo: today).where('checkOut', isEqualTo: null).limit(1).get();
      if (snap.docs.isEmpty) return Left(Failure('No se encontró registro de entrada para hoy'));
      final doc = snap.docs.first;
      final data = doc.data();
      final checkIn = (data['checkIn'] as Timestamp?)?.toDate() ?? now;
      final hours = now.difference(checkIn).inMinutes / 60.0;
      await _firestore.collection('attendance').doc(doc.id).update({'checkOut': now, 'hoursWorked': hours});
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error registrando salida: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> addAttendanceRecord(domain.Attendance record) async {
    try {
      await _firestore.collection('attendance').add({
        'workerId': record.workerId,
        'date': record.date,
        'checkIn': record.checkIn,
        'checkOut': record.checkOut,
        'hoursWorked': record.hoursWorked,
        'overtime': record.overtime,
        'status': record.status,
      });
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error agregando registro de asistencia: ${e.toString()}'));
    }
  }
}

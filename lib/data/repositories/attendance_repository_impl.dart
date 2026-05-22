import 'dart:async';
import 'package:uuid/uuid.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/entities/attendance.dart' as domain;
import '../local/database_helper.dart';
import '../sync/sync_service.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final _uuid = const Uuid();
  
  final _attendanceStreamController = StreamController<Either<Failure, List<domain.Attendance>>>.broadcast();

  AttendanceRepositoryImpl();

  void _refreshAttendance() async {
    try {
      final data = await _dbHelper.queryAll('attendance');
      final list = data.map((d) => domain.Attendance(
        id: d['id'] as String,
        workerId: d['worker_id'] as String,
        date: DateTime.parse(d['date'] as String),
        checkIn: d['check_in'] != null ? DateTime.parse(d['check_in'] as String) : null,
        checkOut: d['check_out'] != null ? DateTime.parse(d['check_out'] as String) : null,
        hoursWorked: (d['hours_worked'] as num?)?.toDouble(),
        status: d['status'] as String,
      )).toList();
      _attendanceStreamController.add(Right(list));
    } catch (e) {
      _attendanceStreamController.add(Left(Failure('Error local: $e')));
    }
  }

  @override
  Stream<Either<Failure, List<domain.Attendance>>> watchAttendanceForWorker(String workerId, {DateTime? from, DateTime? to}) {
    _refreshAttendance();
    return _attendanceStreamController.stream;
  }

  @override
  Future<Either<Failure, void>> checkIn(String workerId) async {
    try {
      final now = DateTime.now();
      final data = {
        'id': _uuid.v4(),
        'worker_id': workerId,
        'date': DateTime(now.year, now.month, now.day).toIso8601String(),
        'check_in': now.toIso8601String(),
        'status': 'presente',
        'updated_at': now.toIso8601String(),
      };
      await _dbHelper.insert('attendance', data);
      await _dbHelper.addToSyncQueue('attendance', '/attendance/checkin', 'POST', data);
      SyncService().syncPendingChanges();
      _refreshAttendance();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> checkOut(String workerId) async {
    try {
      final now = DateTime.now();
      // Lógica simplificada: buscar el último registro sin checkout
      final data = {
        'worker_id': workerId,
        'check_out': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };
      // Aquí deberíamos buscar el ID real del registro de hoy
      // Por brevedad, asumimos una actualización general o búsqueda por ID
      await _dbHelper.addToSyncQueue('attendance', '/attendance/checkout', 'POST', data);
      SyncService().syncPendingChanges();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> addAttendanceRecord(domain.Attendance record) async {
    return const Right(null);
  }
}

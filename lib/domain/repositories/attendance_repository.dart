import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../entities/attendance.dart';

abstract class AttendanceRepository {
  Stream<Either<Failure, List<Attendance>>> watchAttendanceForWorker(String workerId, {DateTime? from, DateTime? to});
  Future<Either<Failure, void>> checkIn(String workerId);
  Future<Either<Failure, void>> checkOut(String workerId);
  Future<Either<Failure, void>> addAttendanceRecord(Attendance record);
}

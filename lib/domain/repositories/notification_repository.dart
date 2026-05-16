import '../../core/utils/either.dart';
import '../../core/error/failure.dart';

abstract class NotificationRepository {
  Future<Either<Failure, void>> sendTaskAssigned(String workerId, String title, String body, {Map<String, dynamic>? data});
  Future<Either<Failure, void>> sendTaskCompleted(String adminId, String title, String body, {Map<String, dynamic>? data});
}

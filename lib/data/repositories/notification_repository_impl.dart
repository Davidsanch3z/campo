import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl();

  @override
  Future<Either<Failure, void>> sendTaskAssigned(String workerId, String title, String body, {Map<String, dynamic>? data}) async {
    // Por ahora deshabilitado para evitar FirebaseException
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> sendTaskCompleted(String adminId, String title, String body, {Map<String, dynamic>? data}) async {
    return const Right(null);
  }
}

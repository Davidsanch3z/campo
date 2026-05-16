import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/notification_repository.dart';

/// Implementación que escribe notificaciones en Firestore; una Cloud Function
/// puede escuchar la colección y enviar el FCM real.
class NotificationRepositoryImpl implements NotificationRepository {
  final FirebaseFirestore _firestore;

  NotificationRepositoryImpl({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<Either<Failure, void>> _writeNotification(String toUserId, Map<String, dynamic> payload) async {
    try {
      await _firestore.collection('users').doc(toUserId).collection('notifications').add(payload);
      // También escribir en colección global para auditoría
      await _firestore.collection('notifications').add({...payload, 'to': toUserId});
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error creando notificación: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> sendTaskAssigned(String workerId, String title, String body, {Map<String, dynamic>? data}) async {
    final payload = {
      'title': title,
      'body': body,
      'data': data ?? {},
      'type': 'task_assigned',
      'createdAt': DateTime.now(),
      'read': false,
    };
    return _writeNotification(workerId, payload);
  }

  @override
  Future<Either<Failure, void>> sendTaskCompleted(String adminId, String title, String body, {Map<String, dynamic>? data}) async {
    final payload = {
      'title': title,
      'body': body,
      'data': data ?? {},
      'type': 'task_completed',
      'createdAt': DateTime.now(),
      'read': false,
    };
    return _writeNotification(adminId, payload);
  }
}

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/entities/task.dart' as domain;

class TaskRepositoryImpl implements TaskRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  TaskRepositoryImpl({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  @override
  Stream<Either<Failure, List<domain.Task>>> watchAllTasks() async* {
    try {
      await for (final snap in _firestore.collection('tasks').orderBy('createdAt', descending: true).snapshots()) {
        final list = snap.docs.map((d) {
          final m = d.data();
          return domain.Task(
            id: d.id,
            title: m['title'] as String? ?? '',
            description: m['description'] as String? ?? '',
            assignedTo: m['assignedTo'] as String? ?? '',
            assignedBy: m['assignedBy'] as String? ?? '',
            area: m['area'] as String? ?? '',
            priority: m['priority'] as String? ?? 'media',
            status: m['status'] as String? ?? 'pendiente',
            dueDate: (m['dueDate'] as Timestamp?)?.toDate(),
            completedAt: (m['completedAt'] as Timestamp?)?.toDate(),
            evidencePhotoUrl: m['evidencePhotoUrl'] as String?,
            notes: m['notes'] as String?,
            createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          );
        }).toList();
        yield Right(list);
      }
    } catch (e) {
      yield Left(Failure('Error leyendo tareas: ${e.toString()}'));
    }
  }

  @override
  Stream<Either<Failure, List<domain.Task>>> watchTasksForWorker(String workerId) async* {
    try {
      await for (final snap in _firestore.collection('tasks').where('assignedTo', isEqualTo: workerId).orderBy('createdAt', descending: true).snapshots()) {
        final list = snap.docs.map((d) {
          final m = d.data();
          return domain.Task(
            id: d.id,
            title: m['title'] as String? ?? '',
            description: m['description'] as String? ?? '',
            assignedTo: m['assignedTo'] as String? ?? '',
            assignedBy: m['assignedBy'] as String? ?? '',
            area: m['area'] as String? ?? '',
            priority: m['priority'] as String? ?? 'media',
            status: m['status'] as String? ?? 'pendiente',
            dueDate: (m['dueDate'] as Timestamp?)?.toDate(),
            completedAt: (m['completedAt'] as Timestamp?)?.toDate(),
            evidencePhotoUrl: m['evidencePhotoUrl'] as String?,
            notes: m['notes'] as String?,
            createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          );
        }).toList();
        yield Right(list);
      }
    } catch (e) {
      yield Left(Failure('Error leyendo tareas del trabajador: ${e.toString()}'));
    }
  }

  Map<String, dynamic> _toMap(domain.Task t) => {
    'title': t.title,
    'description': t.description,
    'assignedTo': t.assignedTo,
    'assignedBy': t.assignedBy,
    'area': t.area,
    'priority': t.priority,
    'status': t.status,
    'dueDate': t.dueDate,
    'completedAt': t.completedAt,
    'evidencePhotoUrl': t.evidencePhotoUrl,
    'notes': t.notes,
    'createdAt': t.createdAt,
  };

  @override
  Future<Either<Failure, void>> addTask(domain.Task task) async {
    try {
      await _firestore.collection('tasks').add(_toMap(task));
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error creando tarea: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updateTask(domain.Task task) async {
    try {
      await _firestore.collection('tasks').doc(task.id).update(_toMap(task));
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error actualizando tarea: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> uploadEvidence(String taskId, String filePath) async {
    try {
      final file = File(filePath);
      final ref = _storage.ref().child('tasks/$taskId/${DateTime.now().millisecondsSinceEpoch}_${file.uri.pathSegments.last}');
      final uploadTask = await ref.putFile(file);
      final url = await uploadTask.ref.getDownloadURL();
      await _firestore.collection('tasks').doc(taskId).update({'evidencePhotoUrl': url});
      return Right(url);
    } catch (e) {
      return Left(Failure('Error subiendo evidencia: ${e.toString()}'));
    }
  }
}

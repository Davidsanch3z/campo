import 'dart:async';
import 'package:uuid/uuid.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/entities/task.dart' as domain;
import '../local/database_helper.dart';

class TaskRepositoryImpl implements TaskRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final _uuid = const Uuid();
  
  final _tasksStreamController = StreamController<Either<Failure, List<domain.Task>>>.broadcast();

  TaskRepositoryImpl();

  void _refreshTasks() async {
    try {
      final data = await _dbHelper.queryAll('tasks');
      final list = data.map((d) => domain.Task(
        id: d['id'] as String,
        title: d['title'] as String,
        description: d['description'] as String? ?? '',
        assignedTo: d['assigned_to'] as String? ?? '',
        assignedBy: '', // En offline usualmente es el admin local
        area: d['area'] as String,
        priority: d['priority'] as String,
        status: d['status'] as String,
        dueDate: DateTime.tryParse(d['due_date'] as String? ?? ''),
        createdAt: DateTime.parse(d['updated_at'] as String),
      )).toList();
      _tasksStreamController.add(Right(list));
    } catch (e) {
      _tasksStreamController.add(Left(Failure('Error local: $e')));
    }
  }

  @override
  Stream<Either<Failure, List<domain.Task>>> watchAllTasks() {
    _refreshTasks();
    return _tasksStreamController.stream;
  }

  @override
  Stream<Either<Failure, List<domain.Task>>> watchTasksForWorker(String workerId) async* {
    final db = await _dbHelper.database;
    final res = await db.query('tasks', where: 'assigned_to = ?', whereArgs: [workerId]);
    final list = res.map((d) => domain.Task(
      id: d['id'] as String,
      title: d['title'] as String,
      description: d['description'] as String? ?? '',
      assignedTo: d['assigned_to'] as String? ?? '',
      assignedBy: '',
      area: d['area'] as String,
      priority: d['priority'] as String,
      status: d['status'] as String,
      dueDate: DateTime.tryParse(d['due_date'] as String? ?? ''),
      createdAt: DateTime.parse(d['updated_at'] as String),
    )).toList();
    yield Right(list);
  }

  Map<String, dynamic> _toLocalMap(domain.Task t) => {
    'id': t.id.isEmpty ? _uuid.v4() : t.id,
    'title': t.title,
    'description': t.description,
    'assigned_to': t.assignedTo,
    'area': t.area,
    'priority': t.priority,
    'status': t.status,
    'due_date': t.dueDate?.toIso8601String(),
    'sync_status': 'pending',
    'updated_at': DateTime.now().toIso8601String(),
  };

  @override
  Future<Either<Failure, void>> addTask(domain.Task task) async {
    try {
      final data = _toLocalMap(task);
      await _dbHelper.insert('tasks', data);
      await _dbHelper.addToSyncQueue('tasks', '/tasks', 'POST', data);
      _refreshTasks();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateTask(domain.Task task) async {
    try {
      final data = _toLocalMap(task);
      await _dbHelper.update('tasks', data);
      await _dbHelper.addToSyncQueue('tasks', '/tasks/${task.id}', 'PUT', data);
      _refreshTasks();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> uploadEvidence(String taskId, String filePath) async {
    // TODO: Implementar subida de archivos a MySQL/Servidor
    return Left(Failure('No implementado aún para MySQL'));
  }
}

import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../entities/task.dart';

abstract class TaskRepository {
  Stream<Either<Failure, List<Task>>> watchTasksForWorker(String workerId);
  Stream<Either<Failure, List<Task>>> watchAllTasks();
  Future<Either<Failure, void>> addTask(Task task);
  Future<Either<Failure, void>> updateTask(Task task);
  Future<Either<Failure, String>> uploadEvidence(String taskId, String filePath);
}

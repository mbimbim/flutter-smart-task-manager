import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/task_model.dart';

abstract class TaskRepository {
  Future<Either<Failure, List<TaskModel>>> getTasks(String token, int userId);
  Future<Either<Failure, TaskModel>> createTask(String token, TaskModel task);
  Future<Either<Failure, TaskModel>> updateTask(String token, TaskModel task);
  Future<Either<Failure, void>> deleteTask(String token, int? taskId, String? localId);
  Future<Either<Failure, List<TaskModel>>> syncTasks(String token);
}

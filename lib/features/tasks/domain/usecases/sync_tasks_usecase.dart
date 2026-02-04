import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/task_model.dart';
import '../repositories/task_repository.dart';

class SyncTasksUseCase {
  final TaskRepository repository;

  SyncTasksUseCase(this.repository);

  Future<Either<Failure, List<TaskModel>>> call(String token) async {
    return await repository.syncTasks(token);
  }
}

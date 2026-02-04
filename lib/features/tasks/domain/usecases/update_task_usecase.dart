import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/task_model.dart';
import '../repositories/task_repository.dart';

class UpdateTaskUseCase {
  final TaskRepository repository;

  UpdateTaskUseCase(this.repository);

  Future<Either<Failure, TaskModel>> call(String token, TaskModel task) async {
    return await repository.updateTask(token, task);
  }
}

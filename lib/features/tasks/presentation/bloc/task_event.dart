import 'package:equatable/equatable.dart';
import '../../../tasks/data/models/task_model.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class LoadTasksEvent extends TaskEvent {
  final String token;
  final int userId;

  const LoadTasksEvent({required this.token, required this.userId});

  @override
  List<Object?> get props => [token, userId];
}

class CreateTaskEvent extends TaskEvent {
  final String token;
  final TaskModel task;

  const CreateTaskEvent({required this.token, required this.task});

  @override
  List<Object?> get props => [token, task];
}

class UpdateTaskEvent extends TaskEvent {
  final String token;
  final TaskModel task;

  const UpdateTaskEvent({required this.token, required this.task});

  @override
  List<Object?> get props => [token, task];
}

class DeleteTaskEvent extends TaskEvent {
  final String token;
  final int? taskId;
  final String? localId;

  const DeleteTaskEvent({
    required this.token,
    this.taskId,
    this.localId,
  });

  @override
  List<Object?> get props => [token, taskId, localId];
}

class SyncTasksEvent extends TaskEvent {
  final String token;

  const SyncTasksEvent({required this.token});

  @override
  List<Object?> get props => [token];
}

class FilterTasksEvent extends TaskEvent {
  final String? status;

  const FilterTasksEvent({this.status});

  @override
  List<Object?> get props => [status];
}

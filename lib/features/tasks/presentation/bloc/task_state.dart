import 'package:equatable/equatable.dart';
import '../../../tasks/data/models/task_model.dart';

abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  final String? filterStatus;

  const TaskLoaded(this.tasks, {this.filterStatus});

  List<TaskModel> get filteredTasks {
    if (filterStatus == null || filterStatus!.isEmpty) {
      return tasks;
    }
    return tasks.where((task) => task.status == filterStatus).toList();
  }

  @override
  List<Object?> get props => [tasks, filterStatus];
}

class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);

  @override
  List<Object?> get props => [message];
}

class TaskOperationSuccess extends TaskState {
  final String message;

  const TaskOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class TaskSyncing extends TaskState {}

class TaskSyncSuccess extends TaskState {
  final String message;

  const TaskSyncSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

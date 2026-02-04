import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/task_model.dart';
import '../../domain/usecases/create_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/sync_tasks_usecase.dart';
import '../../domain/usecases/update_task_usecase.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final GetTasksUseCase getTasksUseCase;
  final CreateTaskUseCase createTaskUseCase;
  final UpdateTaskUseCase updateTaskUseCase;
  final DeleteTaskUseCase deleteTaskUseCase;
  final SyncTasksUseCase syncTasksUseCase;

  String? _currentFilterStatus;

  TaskBloc({
    required this.getTasksUseCase,
    required this.createTaskUseCase,
    required this.updateTaskUseCase,
    required this.deleteTaskUseCase,
    required this.syncTasksUseCase,
  }) : super(TaskInitial()) {
    on<LoadTasksEvent>(_onLoadTasks);
    on<CreateTaskEvent>(_onCreateTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<SyncTasksEvent>(_onSyncTasks);
    on<FilterTasksEvent>(_onFilterTasks);
  }

  Future<void> _onLoadTasks(LoadTasksEvent event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    
    final result = await getTasksUseCase(event.token, event.userId);
    
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (tasks) => emit(TaskLoaded(tasks, filterStatus: _currentFilterStatus)),
    );
  }

  Future<void> _onCreateTask(CreateTaskEvent event, Emitter<TaskState> emit) async {
    final currentState = state;
    
    final result = await createTaskUseCase(event.token, event.task);
    
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (task) {
        if (currentState is TaskLoaded) {
          final updatedTasks = <TaskModel>[...currentState.tasks, task];
          emit(TaskLoaded(updatedTasks, filterStatus: _currentFilterStatus));
        }
        emit(const TaskOperationSuccess('Task created successfully'));
      },
    );
  }

  Future<void> _onUpdateTask(UpdateTaskEvent event, Emitter<TaskState> emit) async {
    final currentState = state;
    
    final result = await updateTaskUseCase(event.token, event.task);
    
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (updatedTask) {
        if (currentState is TaskLoaded) {
          final updatedTasks = currentState.tasks.map((task) {
            if (task.id == updatedTask.id || task.localId == updatedTask.localId) {
              return updatedTask;
            }
            return task;
          }).toList();
          emit(TaskLoaded(updatedTasks, filterStatus: _currentFilterStatus));
        }
        emit(const TaskOperationSuccess('Task updated successfully'));
      },
    );
  }

  Future<void> _onDeleteTask(DeleteTaskEvent event, Emitter<TaskState> emit) async {
    final currentState = state;
    
    final result = await deleteTaskUseCase(event.token, event.taskId, event.localId);
    
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (_) {
        if (currentState is TaskLoaded) {
          final updatedTasks = currentState.tasks.where((task) {
            if (event.taskId != null) {
              return task.id != event.taskId;
            } else {
              return task.localId != event.localId;
            }
          }).toList();
          emit(TaskLoaded(updatedTasks, filterStatus: _currentFilterStatus));
        }
        emit(const TaskOperationSuccess('Task deleted successfully'));
      },
    );
  }

  Future<void> _onSyncTasks(SyncTasksEvent event, Emitter<TaskState> emit) async {
    emit(TaskSyncing());
    
    final result = await syncTasksUseCase(event.token);
    
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (syncedTasks) => emit(const TaskSyncSuccess('Tasks synced successfully')),
    );
  }

  void _onFilterTasks(FilterTasksEvent event, Emitter<TaskState> emit) {
    _currentFilterStatus = event.status;
    
    if (state is TaskLoaded) {
      final currentState = state as TaskLoaded;
      emit(TaskLoaded(currentState.tasks, filterStatus: event.status));
    }
  }
}

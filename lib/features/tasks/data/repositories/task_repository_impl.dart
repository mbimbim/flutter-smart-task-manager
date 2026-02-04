import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_data_source.dart';
import '../datasources/task_remote_data_source.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remoteDataSource;
  final TaskLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  TaskRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<TaskModel>>> getTasks(String token, int userId) async {
    try {
      // Always return local tasks first
      final localTasks = await localDataSource.getCachedTasks();
      
      // Try to sync with server in background
      if (await networkInfo.isConnected) {
        try {
          final remoteTasks = await remoteDataSource.getTasks(token, userId);
          await localDataSource.cacheTasks(remoteTasks);
          return Right(remoteTasks);
        } catch (e) {
          // If server fails, return local tasks
          return Right(localTasks);
        }
      }
      
      return Right(localTasks);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, TaskModel>> createTask(String token, TaskModel task) async {
    try {
      // Save locally first
      final localTask = task.copyWith(
        localId: DateTime.now().millisecondsSinceEpoch.toString(),
        isSynced: false,
      );
      await localDataSource.cacheTask(localTask);

      // Try to sync with server
      if (await networkInfo.isConnected) {
        try {
          final remoteTask = await remoteDataSource.createTask(token, localTask);
          final syncedTask = remoteTask.copyWith(isSynced: true);
          await localDataSource.updateCachedTask(syncedTask);
          return Right(syncedTask);
        } catch (e) {
          // If server fails, return local task
          return Right(localTask);
        }
      }
      
      return Right(localTask);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, TaskModel>> updateTask(String token, TaskModel task) async {
    try {
      // Update locally first
      final localTask = task.copyWith(isSynced: false);
      await localDataSource.updateCachedTask(localTask);

      // Try to sync with server
      if (await networkInfo.isConnected) {
        try {
          final remoteTask = await remoteDataSource.updateTask(token, localTask);
          final syncedTask = remoteTask.copyWith(isSynced: true);
          await localDataSource.updateCachedTask(syncedTask);
          return Right(syncedTask);
        } catch (e) {
          // If server fails, return local task
          return Right(localTask);
        }
      }
      
      return Right(localTask);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(String token, int? taskId, String? localId) async {
    try {
      final taskKey = taskId?.toString() ?? localId;
      if (taskKey == null) {
        return const Left(CacheFailure('Invalid task identifier'));
      }

      // Delete locally first
      await localDataSource.deleteCachedTask(taskKey);

      // Try to delete from server if task has server ID
      if (taskId != null && await networkInfo.isConnected) {
        try {
          await remoteDataSource.deleteTask(token, taskId);
        } catch (e) {
          // Task deleted locally, sync will handle server deletion later
        }
      }
      
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<TaskModel>>> syncTasks(String token) async {
    if (await networkInfo.isConnected) {
      try {
        final unsyncedTasks = await localDataSource.getUnsyncedTasks();
        
        if (unsyncedTasks.isEmpty) {
          return const Right([]);
        }

        final syncedTasks = await remoteDataSource.syncTasks(token, unsyncedTasks);
        
        // Update local tasks with synced data
        for (var task in syncedTasks) {
          await localDataSource.updateCachedTask(task.copyWith(isSynced: true));
        }
        
        return Right(syncedTasks);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(e.message));
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}

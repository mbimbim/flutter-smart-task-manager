import 'package:hive/hive.dart';
import '../../../../core/error/exceptions.dart';
import '../models/task_model.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getCachedTasks();
  Future<void> cacheTasks(List<TaskModel> tasks);
  Future<void> cacheTask(TaskModel task);
  Future<void> updateCachedTask(TaskModel task);
  Future<void> deleteCachedTask(String taskKey);
  Future<List<TaskModel>> getUnsyncedTasks();
  Future<void> clearCache();
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  final Box<TaskModel> taskBox;

  TaskLocalDataSourceImpl(this.taskBox);

  @override
  Future<List<TaskModel>> getCachedTasks() async {
    try {
      return taskBox.values.toList();
    } catch (e) {
      throw CacheException('Failed to get cached tasks: $e');
    }
  }

  @override
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    try {
      await taskBox.clear();
      for (var task in tasks) {
        final key = task.id?.toString() ?? task.localId ?? DateTime.now().millisecondsSinceEpoch.toString();
        await taskBox.put(key, task);
      }
    } catch (e) {
      throw CacheException('Failed to cache tasks: $e');
    }
  }

  @override
  Future<void> cacheTask(TaskModel task) async {
    try {
      final key = task.id?.toString() ?? task.localId ?? DateTime.now().millisecondsSinceEpoch.toString();
      await taskBox.put(key, task);
    } catch (e) {
      throw CacheException('Failed to cache task: $e');
    }
  }

  @override
  Future<void> updateCachedTask(TaskModel task) async {
    try {
      final key = task.id?.toString() ?? task.localId;
      if (key != null) {
        await taskBox.put(key, task);
      } else {
        throw CacheException('Task has no valid key');
      }
    } catch (e) {
      throw CacheException('Failed to update cached task: $e');
    }
  }

  @override
  Future<void> deleteCachedTask(String taskKey) async {
    try {
      await taskBox.delete(taskKey);
    } catch (e) {
      throw CacheException('Failed to delete cached task: $e');
    }
  }

  @override
  Future<List<TaskModel>> getUnsyncedTasks() async {
    try {
      return taskBox.values.where((task) => !task.isSynced).toList();
    } catch (e) {
      throw CacheException('Failed to get unsynced tasks: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await taskBox.clear();
    } catch (e) {
      throw CacheException('Failed to clear cache: $e');
    }
  }
}

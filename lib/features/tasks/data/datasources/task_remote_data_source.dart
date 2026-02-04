import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/constants.dart';
import '../models/task_model.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks(String token, int userId);
  Future<TaskModel> createTask(String token, TaskModel task);
  Future<TaskModel> updateTask(String token, TaskModel task);
  Future<void> deleteTask(String token, int taskId);
  Future<List<TaskModel>> syncTasks(String token, List<TaskModel> localTasks);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final Dio dio;

  TaskRemoteDataSourceImpl(this.dio);

  @override
  Future<List<TaskModel>> getTasks(String token, int userId) async {
    try {
      final response = await dio.get(
        '${AppConstants.baseUrl}${AppConstants.tasksEndpoint}',
        queryParameters: {'user_id': userId},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          final List<dynamic> tasksJson = data['data'];
          return tasksJson.map((json) => TaskModel.fromJson(json)).toList();
        } else {
          throw ServerException(data['message'] ?? 'Failed to get tasks');
        }
      } else {
        throw ServerException('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw ServerException(e.response?.data['message']);
      }
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }

  @override
  Future<TaskModel> createTask(String token, TaskModel task) async {
    try {
      final response = await dio.post(
        '${AppConstants.baseUrl}${AppConstants.createTaskEndpoint}',
        data: task.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data['success'] == true) {
          return TaskModel.fromJson(data['data']);
        } else {
          throw ServerException(data['message'] ?? 'Failed to create task');
        }
      } else {
        throw ServerException('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw ServerException(e.response?.data['message']);
      }
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }

  @override
  Future<TaskModel> updateTask(String token, TaskModel task) async {
    try {
      final response = await dio.put(
        '${AppConstants.baseUrl}${AppConstants.updateTaskEndpoint}',
        data: task.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          return TaskModel.fromJson(data['data']);
        } else {
          throw ServerException(data['message'] ?? 'Failed to update task');
        }
      } else {
        throw ServerException('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw ServerException(e.response?.data['message']);
      }
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }

  @override
  Future<void> deleteTask(String token, int taskId) async {
    try {
      final response = await dio.delete(
        '${AppConstants.baseUrl}${AppConstants.deleteTaskEndpoint}',
        data: {'id': taskId},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] != true) {
          throw ServerException(data['message'] ?? 'Failed to delete task');
        }
      } else {
        throw ServerException('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw ServerException(e.response?.data['message']);
      }
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }

  @override
  Future<List<TaskModel>> syncTasks(String token, List<TaskModel> localTasks) async {
    try {
      final response = await dio.post(
        '${AppConstants.baseUrl}${AppConstants.syncTasksEndpoint}',
        data: {
          'tasks': localTasks.map((task) => task.toJson()).toList(),
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['success'] == true) {
          final List<dynamic> tasksJson = data['data'];
          return tasksJson.map((json) => TaskModel.fromJson(json)).toList();
        } else {
          throw ServerException(data['message'] ?? 'Failed to sync tasks');
        }
      } else {
        throw ServerException('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response?.data != null && e.response?.data['message'] != null) {
        throw ServerException(e.response?.data['message']);
      }
      throw NetworkException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }
}

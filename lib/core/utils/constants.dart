class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://10.33.240.43/task_management_api';
  static const String apiVersionxx = '/api';
  
  // API Endpoints
  static const String loginEndpoint = '/auth/login.php';
  static const String registerEndpoint = '/auth/register.php';
  static const String tasksEndpoint = '/tasks/index.php';
  static const String createTaskEndpoint = '/tasks/create.php';
  static const String updateTaskEndpoint = '/tasks/update.php';
  static const String deleteTaskEndpoint = '/tasks/delete.php';
  static const String syncTasksEndpoint = '/tasks/sync.php';
  
  // Hive Boxes
  static const String userBox = 'userBox';
  static const String taskBox = 'taskBox';
  static const String settingsBox = 'settingsBox';
  
  // Shared Preferences Keys
  static const String keyToken = 'token';
  static const String keyUserId = 'userId';
  static const String keyUserName = 'userName';
  static const String keyUserEmail = 'userEmail';
  static const String keyThemeMode = 'themeMode';
  
  // Task Status
  static const String statusPending = 'pending';
  static const String statusInProgress = 'in_progress';
  static const String statusDone = 'done';
}

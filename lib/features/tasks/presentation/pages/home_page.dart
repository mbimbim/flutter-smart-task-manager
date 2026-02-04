import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../core/utils/constants.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../tasks/data/models/task_model.dart';
import '../../../theme/presentation/bloc/theme_bloc.dart';
import '../../../theme/presentation/bloc/theme_event.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import '../widgets/task_card.dart';
import '../widgets/add_edit_task_dialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _selectedFilter;
  UserModel? _currentUser;
  
  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _currentUser = authState.user;
      context.read<TaskBloc>().add(
            LoadTasksEvent(
              token: authState.user.token ?? '',
              userId: authState.user.id,
            ),
          );
    }
  }

  void _showAddTaskDialog() {
    if (_currentUser != null) {
      showDialog(
        context: context,
        builder: (context) => AddEditTaskDialog(
          userId: _currentUser!.id,
          token: _currentUser!.token ?? '',
        ),
      );
    }
  }

  void _showEditTaskDialog(TaskModel task) {
    if (_currentUser != null) {
      showDialog(
        context: context,
        builder: (context) => AddEditTaskDialog(
          userId: _currentUser!.id,
          token: _currentUser!.token ?? '',
          task: task,
        ),
      );
    }
  }

  void _deleteTask(TaskModel task) {
    if (_currentUser != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text(AppStrings.deleteTask),
          content: const Text('Are you sure you want to delete this task?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<TaskBloc>().add(
                      DeleteTaskEvent(
                        token: _currentUser!.token ?? '',
                        taskId: task.id,
                        localId: task.localId,
                      ),
                    );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorLight,
              ),
              child: const Text(AppStrings.delete),
            ),
          ],
        ),
      );
    }
  }

  void _syncTasks() {
    if (_currentUser != null) {
      context.read<TaskBloc>().add(
            SyncTasksEvent(token: _currentUser!.token ?? ''),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.myTasks),
        actions: [
          // Sync Button
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: _syncTasks,
          ),
          // Settings/Profile
          PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            itemBuilder: (context) => [
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.brightness_6),
                  title: const Text(AppStrings.darkMode),
                  trailing: BlocBuilder<ThemeBloc, ThemeMode>(
                    builder: (context, themeMode) {
                      return Switch(
                        value: themeMode == ThemeMode.dark,
                        onChanged: (value) {
                          context.read<ThemeBloc>().add(ToggleThemeEvent());
                        },
                      );
                    },
                  ),
                ),
              ),
              PopupMenuItem(
                onTap: () {
                  Future.delayed(Duration.zero, () {
                    context.read<AuthBloc>().add(LogoutEvent());
                    Navigator.pushReplacementNamed(context, '/login');
                  });
                },
                child: const ListTile(
                  leading: Icon(Icons.logout),
                  title: Text(AppStrings.logout),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedFilter == null,
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = null;
                      });
                      context.read<TaskBloc>().add(const FilterTasksEvent());
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text(AppStrings.pending),
                    selected: _selectedFilter == AppConstants.statusPending,
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = AppConstants.statusPending;
                      });
                      context.read<TaskBloc>().add(
                            const FilterTasksEvent(
                              status: AppConstants.statusPending,
                            ),
                          );
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text(AppStrings.inProgress),
                    selected: _selectedFilter == AppConstants.statusInProgress,
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = AppConstants.statusInProgress;
                      });
                      context.read<TaskBloc>().add(
                            const FilterTasksEvent(
                              status: AppConstants.statusInProgress,
                            ),
                          );
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text(AppStrings.done),
                    selected: _selectedFilter == AppConstants.statusDone,
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = AppConstants.statusDone;
                      });
                      context.read<TaskBloc>().add(
                            const FilterTasksEvent(
                              status: AppConstants.statusDone,
                            ),
                          );
                    },
                  ),
                ],
              ),
            ),
          ),
          
          // Task List
          Expanded(
            child: BlocConsumer<TaskBloc, TaskState>(
              listener: (context, state) {
                if (state is TaskError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.errorLight,
                    ),
                  );
                } else if (state is TaskOperationSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.success,
                    ),
                  );
                  _loadTasks();
                } else if (state is TaskSyncSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.success,
                    ),
                  );
                  _loadTasks();
                }
              },
              builder: (context, state) {
                if (state is TaskLoading || state is TaskSyncing) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is TaskLoaded) {
                  final tasks = state.filteredTasks;
                  
                  if (tasks.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.task_outlined,
                            size: 100,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            AppStrings.noTasks,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Colors.grey[400],
                                ),
                          ),
                        ],
                      ),
                    );
                  }
                  
                  return RefreshIndicator(
                    onRefresh: () async {
                      _loadTasks();
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        return TaskCard(
                          task: tasks[index],
                          onTap: () => _showEditTaskDialog(tasks[index]),
                          onDelete: () => _deleteTask(tasks[index]),
                          onStatusChanged: (newStatus) {
                            final updatedTask = tasks[index].copyWith(
                              status: newStatus,
                              updatedAt: DateTime.now(),
                            );
                            context.read<TaskBloc>().add(
                                  UpdateTaskEvent(
                                    token: _currentUser!.token ?? '',
                                    task: updatedTask,
                                  ),
                                );
                          },
                        );
                      },
                    ),
                  );
                }
                
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskDialog,
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.addTask),
      ),
    );
  }
}

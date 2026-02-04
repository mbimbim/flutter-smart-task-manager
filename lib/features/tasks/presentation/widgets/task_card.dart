import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../core/utils/constants.dart';
import '../../data/models/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final Function(String) onStatusChanged;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDelete,
    required this.onStatusChanged,
  });

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.statusPending:
        return AppColors.statusPending;
      case AppConstants.statusInProgress:
        return AppColors.statusInProgress;
      case AppConstants.statusDone:
        return AppColors.statusDone;
      default:
        return AppColors.statusPending;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case AppConstants.statusPending:
        return AppStrings.pending;
      case AppConstants.statusInProgress:
        return AppStrings.inProgress;
      case AppConstants.statusDone:
        return AppStrings.done;
      default:
        return AppStrings.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with status and sync icon
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(task.status).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getStatusText(task.status),
                      style: TextStyle(
                        color: _getStatusColor(task.status),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (!task.isSynced)
                    Icon(
                      Icons.sync_disabled,
                      size: 16,
                      color: Colors.orange[700],
                    ),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text(AppStrings.editTask),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: AppColors.errorLight),
                            SizedBox(width: 8),
                            Text(
                              AppStrings.deleteTask,
                              style: TextStyle(color: AppColors.errorLight),
                            ),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'edit') {
                        onTap();
                      } else if (value == 'delete') {
                        onDelete();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Title
              Text(
                task.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: task.status == AppConstants.statusDone
                          ? TextDecoration.lineThrough
                          : null,
                    ),
              ),
              const SizedBox(height: 8),
              
              // Description
              Text(
                task.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              
              // Footer with date and status buttons
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('MMM dd, yyyy').format(task.updatedAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                  ),
                  const Spacer(),
                  
                  // Quick status change buttons
                  Row(
                    children: [
                      if (task.status != AppConstants.statusPending)
                        IconButton(
                          icon: const Icon(Icons.pending_outlined, size: 20),
                          color: AppColors.statusPending,
                          onPressed: () => onStatusChanged(AppConstants.statusPending),
                          tooltip: AppStrings.pending,
                        ),
                      if (task.status != AppConstants.statusInProgress)
                        IconButton(
                          icon: const Icon(Icons.hourglass_empty, size: 20),
                          color: AppColors.statusInProgress,
                          onPressed: () => onStatusChanged(AppConstants.statusInProgress),
                          tooltip: AppStrings.inProgress,
                        ),
                      if (task.status != AppConstants.statusDone)
                        IconButton(
                          icon: const Icon(Icons.check_circle_outline, size: 20),
                          color: AppColors.statusDone,
                          onPressed: () => onStatusChanged(AppConstants.statusDone),
                          tooltip: AppStrings.done,
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

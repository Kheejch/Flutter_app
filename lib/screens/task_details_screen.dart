import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class TaskDetailsScreen extends StatefulWidget {
  final Task task; 

  const TaskDetailsScreen({super.key, required this.task});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late Task task;
  final TaskService _taskService = TaskService();

  @override
  void initState() {
    super.initState();
    task = widget.task;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.task_alt,
                color: colorScheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text('Task Details'),
          ],
        ),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/edit-task',
                arguments: task,
              ).then((result) {
                if (result != null && result != 'deleted') {
                  setState(() {
                    task = result as Task;
                  });
                } else if (result == 'deleted') {
                  Navigator.pop(context);
                }
              });
            },
            child: const Text('Edit'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.surface,
                    colorScheme.surface.withOpacity(0.95),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: colorScheme.outline.withOpacity(0.1),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: task.completed
                            ? [
                                Colors.green.withOpacity(0.2),
                                Colors.green.withOpacity(0.1),
                              ]
                            : [
                                colorScheme.primary.withOpacity(0.2),
                                colorScheme.primary.withOpacity(0.1),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: task.completed
                            ? Colors.green.withOpacity(0.3)
                            : colorScheme.primary.withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (task.completed
                                  ? Colors.green
                                  : colorScheme.primary)
                              .withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      _getTaskIcon(task),
                      color: task.completed
                          ? Colors.green
                          : colorScheme.primary,
                      size: 36,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            decoration: task.completed
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: task.completed
                                  ? [
                                      Colors.green.withOpacity(0.15),
                                      Colors.green.withOpacity(0.08),
                                    ]
                                  : [
                                      Colors.orange.withOpacity(0.15),
                                      Colors.orange.withOpacity(0.08),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: task.completed
                                  ? Colors.green.withOpacity(0.4)
                                  : Colors.orange.withOpacity(0.4),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (task.completed
                                        ? Colors.green
                                        : Colors.orange)
                                    .withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: task.completed
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                                child: task.completed
                                    ? const Center(
                                        child: Text('✓',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10)),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                task.completed ? 'Completed' : 'Pending',
                                style: TextStyle(
                                  color: task.completed
                                      ? Colors.green[700]
                                      : Colors.orange[700],
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _buildInfoCard(
              context,
              theme,
              colorScheme,
              title: 'Description',
              child: Text(
                task.description.isEmpty
                    ? 'No description provided'
                    : task.description,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: task.description.isEmpty
                      ? colorScheme.onSurface.withOpacity(0.5)
                      : colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 16),

            _buildInfoCard(
              context,
              theme,
              colorScheme,
              title: 'Due Date & Time',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 12),
                      Text(
                        '${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const SizedBox(width: 12),
                      Text(
                        '${task.dueDate.hour.toString().padLeft(2, '0')}:${task.dueDate.minute.toString().padLeft(2, '0')}',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (task.subtasks.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.surface,
                      colorScheme.surface.withOpacity(0.95),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: colorScheme.outline.withOpacity(0.1),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                      spreadRadius: 0,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Progress',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${(task.progress * 100).toInt()}%',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: task.progress,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        minHeight: 12,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          task.progress == 1.0
                              ? Colors.green[600]!
                              : Colors.green[400]!,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${task.subtasks.where((s) => s.isCompleted).length} of ${task.subtasks.length} subtasks completed',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            if (task.subtasks.isNotEmpty) const SizedBox(height: 16),

            if (task.subtasks.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.surface,
                      colorScheme.surface.withOpacity(0.95),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: colorScheme.outline.withOpacity(0.1),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                      spreadRadius: 0,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Subtasks',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...task.subtasks.asMap().entries.map((entry) {
                      final index = entry.key;
                      final subtask = entry.value;
                      return Container(
                        margin: EdgeInsets.only(
                          bottom: index < task.subtasks.length - 1 ? 12 : 0,
                        ),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: subtask.isCompleted
                                ? [
                                    Colors.green.withOpacity(0.08),
                                    Colors.green.withOpacity(0.03),
                                  ]
                                : [
                                    colorScheme.surfaceContainerHighest,
                                    colorScheme.surfaceContainerHighest
                                        .withOpacity(0.8),
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: subtask.isCompleted
                              ? Border.all(
                                  color: Colors.green.withOpacity(0.4),
                                  width: 1.5,
                                )
                              : Border.all(
                                  color: colorScheme.outline.withOpacity(0.1),
                                  width: 1,
                                ),
                          boxShadow: subtask.isCompleted
                              ? [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: subtask.isCompleted
                                    ? Colors.green
                                    : Colors.transparent,
                                border: Border.all(
                                  color: subtask.isCompleted
                                      ? Colors.green
                                      : colorScheme.onSurface.withOpacity(0.4),
                                  width: 2,
                                ),
                              ),
                              child: subtask.isCompleted
                                  ? const Center(
                                      child: Text('✓',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold)),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                subtask.title,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  decoration: subtask.isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                  color: subtask.isCompleted
                                      ? colorScheme.onSurface.withOpacity(0.5)
                                      : colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            if (task.subtasks.isNotEmpty) const SizedBox(height: 16),

            if (task.repeatType != null && task.repeatType != 'none')
              _buildInfoCard(
                context,
                theme,
                colorScheme,
                title: 'Repeat Settings',
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Text(
                      _getRepeatText(task.repeatType, task.repeatDays),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            if (task.repeatType != null &&
                task.repeatType != 'none') const SizedBox(height: 16),

            _buildInfoCard(
              context,
              theme,
              colorScheme,
              title: 'Task Information',
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Text(
                    'Created: ${_formatDateTime(task.createdAt)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child:                 OutlinedButton(
                  onPressed: () async {
                    if (task.id != null) {
                      try {
                        final newCompleted = !task.completed;
                        await _taskService.markAsCompleted(
                          task.id!,
                          newCompleted,
                        );
                        setState(() {
                          task = task.copyWith(completed: newCompleted);
                        });
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Text(
                                    newCompleted
                                        ? 'Task marked as completed!'
                                        : 'Task marked as pending!',
                                  ),
                                ],
                              ),
                              backgroundColor: Colors.green,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              margin: const EdgeInsets.all(16),
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error updating task: $e'),
                              backgroundColor: colorScheme.error,
                            ),
                          );
                        }
                      }
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        task.completed ? Icons.pending : Icons.check_circle,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        task.completed ? 'Mark Pending' : 'Mark Completed',
                      ),
                    ],
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/edit-task',
                      arguments: task,
                    ).then((result) {
                      if (result != null && result != 'deleted') {
                        setState(() {
                          task = result as Task;
                        });
                      } else if (result == 'deleted') {
                        Navigator.pop(context);
                      }
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.edit, size: 18),
                      SizedBox(width: 8),
                      Text('Edit Task'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme, {
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.surface,
            colorScheme.surface.withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  IconData _getTaskIcon(Task task) {
    if (task.completed) return Icons.check_circle;
    if (task.repeatType == 'daily') return Icons.repeat;
    if (task.repeatType == 'weekly') return Icons.calendar_today;
    return Icons.task;
  }

  String _getRepeatText(String? repeatType, String? repeatDays) {
    if (repeatType == null || repeatType == 'none') {
      return 'No Repeat';
    } else if (repeatType == 'daily') {
      return 'Repeats Daily';
    } else if (repeatType == 'weekly') {
      return 'Repeats Weekly';
    }
    return 'Custom Repeat';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

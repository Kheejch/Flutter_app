import '../models/task.dart';
import 'task_service.dart';
import 'notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RepeatService {
  final TaskService _taskService = TaskService();
  static const String _lastCheckKey = 'last_repeat_check_date';

  Future<void> checkAndProcessRepeatedTasks() async {
    try {

      final prefs = await SharedPreferences.getInstance();
      final lastCheckString = prefs.getString(_lastCheckKey);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      
      DateTime? lastCheckDate;
      if (lastCheckString != null) {
        lastCheckDate = DateTime.parse(lastCheckString);
        final lastCheckDay = DateTime(
          lastCheckDate.year,
          lastCheckDate.month,
          lastCheckDate.day,
        );

        if (lastCheckDay.isAtSameMomentAs(today)) {
          return;
        }
      }

      final allTasks = await _taskService.getAllTasksFuture();
      final repeatedTasks = allTasks.where((task) =>
        task.repeatType != null &&
        task.repeatType != 'none'
      ).toList();

      int tasksCreated = 0;

      for (var task in repeatedTasks) {
        try {
          if (task.repeatType == 'daily') {
            final created = await _processDailyTask(task, lastCheckDate, today);
            if (created) tasksCreated++;
          } else if (task.repeatType == 'weekly') {
            final created = await _processWeeklyTask(task, lastCheckDate, today);
            if (created) tasksCreated++;
          }
        } catch (e) {
          print('Error processing repeated task ${task.id}: $e');
        }
      }

      await prefs.setString(_lastCheckKey, today.toIso8601String());

      if (tasksCreated > 0) {
        print('Created $tasksCreated new repeated tasks');
      }
    } catch (e) {
      print('Error in checkAndProcessRepeatedTasks: $e');
    }
  }

  Future<bool> _processDailyTask(
    Task task,
    DateTime? lastCheckDate,
    DateTime today,
  ) async {
    try {

      final todayTasks = await _taskService.getTodayTasks().first;
      final alreadyExists = todayTasks.any((t) =>
        t.title == task.title &&
        t.repeatType == 'daily' &&
        t.createdAt.year == today.year &&
        t.createdAt.month == today.month &&
        t.createdAt.day == today.day
      );

      if (!alreadyExists) {

        final newDueDate = DateTime(
          today.year,
          today.month,
          today.day,
          task.dueDate.hour,
          task.dueDate.minute,
        );

        final now = DateTime.now();
        final newDueDateTime = newDueDate.isBefore(now)
            ? newDueDate.add(const Duration(days: 1))
            : newDueDate;

        final newTask = Task(
          title: task.title,
          description: task.description,
          dueDate: newDueDateTime,
          completed: false,
          repeatType: task.repeatType,
          repeatDays: task.repeatDays,
          subtasks: task.subtasks.map((s) => Subtask(
            id: '${DateTime.now().millisecondsSinceEpoch}_${s.id}',
            title: s.title,
            isCompleted: false, // Reset subtasks
          )).toList(),
          progress: 0.0, // Reset progress
          notificationTime: task.notificationTime != null
              ? DateTime(
                  newDueDateTime.year,
                  newDueDateTime.month,
                  newDueDateTime.day,
                  task.notificationTime!.hour,
                  task.notificationTime!.minute,
                )
              : null,
        );

        final newTaskId = await _taskService.addTask(newTask);

        final newTaskWithId = newTask.copyWith(id: newTaskId);
        await NotificationService().scheduleTaskNotification(newTaskWithId);

        final taskDueDate = DateTime(
          task.dueDate.year,
          task.dueDate.month,
          task.dueDate.day,
        );
        if (task.id != null && taskDueDate.isBefore(today) && !task.completed) {
          await _taskService.markAsCompleted(task.id!, true);
        }

        return true;
      }
      return false;
    } catch (e) {
      print('Error processing daily task: $e');
      return false;
    }
  }

  Future<bool> _processWeeklyTask(
    Task task,
    DateTime? lastCheckDate,
    DateTime today,
  ) async {
    try {
      if (task.repeatDays == null || task.repeatDays!.isEmpty) {
        return false;
      }

      List<bool> selectedDays = _parseRepeatDays(task.repeatDays!);

      final todayWeekday = today.weekday; // 1 = Monday, 7 = Sunday
      final dayIndex = todayWeekday - 1; // Convert to 0-based index (0 = Monday, 6 = Sunday)

      if (dayIndex < selectedDays.length && selectedDays[dayIndex]) {
        final taskDueDate = DateTime(
          task.dueDate.year,
          task.dueDate.month,
          task.dueDate.day,
        );

        final todayTasks = await _taskService.getTodayTasks().first;
        final alreadyExists = todayTasks.any((t) =>
          t.title == task.title &&
          t.repeatType == 'weekly' &&
          t.createdAt.year == today.year &&
          t.createdAt.month == today.month &&
          t.createdAt.day == today.day
        );

        if (!alreadyExists) {

          final newDueDate = DateTime(
            today.year,
            today.month,
            today.day,
            task.dueDate.hour,
            task.dueDate.minute,
          );

          final now = DateTime.now();
          final newDueDateTime = newDueDate.isBefore(now)
              ? newDueDate.add(const Duration(days: 7))
              : newDueDate;

          final newTask = Task(
            title: task.title,
            description: task.description,
            dueDate: newDueDateTime,
            completed: false,
            repeatType: task.repeatType,
            repeatDays: task.repeatDays,
            subtasks: task.subtasks.map((s) => Subtask(
              id: '${DateTime.now().millisecondsSinceEpoch}_${s.id}',
              title: s.title,
              isCompleted: false, // Reset subtasks
            )).toList(),
            progress: 0.0, // Reset progress
            notificationTime: task.notificationTime != null
                ? DateTime(
                    newDueDateTime.year,
                    newDueDateTime.month,
                    newDueDateTime.day,
                    task.notificationTime!.hour,
                    task.notificationTime!.minute,
                  )
                : null,
          );

          final newTaskId = await _taskService.addTask(newTask);

          final newTaskWithId = newTask.copyWith(id: newTaskId);
          await NotificationService().scheduleTaskNotification(newTaskWithId);

          if (task.id != null && taskDueDate.isBefore(today)) {
            await _taskService.markAsCompleted(task.id!, true);
          }

          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error processing weekly task: $e');
      return false;
    }
  }

  List<bool> _parseRepeatDays(String repeatDaysString) {
    try {

      final cleaned = repeatDaysString
          .replaceAll('[', '')
          .replaceAll(']', '')
          .trim();

      final parts = cleaned.split(',');
      
      return parts.map((part) {
        final trimmed = part.trim().toLowerCase();
        return trimmed == 'true';
      }).toList();
    } catch (e) {
      print('Error parsing repeatDays: $e');
      return List.filled(7, false);
    }
  }

}


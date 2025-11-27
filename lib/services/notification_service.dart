import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import '../models/task.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;

    try {

      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('UTC'));

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      await _requestPermissions();

      _initialized = true;
    } catch (e) {
      print('Error initializing notifications: $e');
    }
  }

  Future<void> _requestPermissions() async {

    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }

  void _onNotificationTapped(NotificationResponse response) {

    print('Notification tapped: ${response.payload}');
  }

  Future<void> scheduleTaskNotification(Task task) async {
    if (!_initialized) {
      await initialize();
    }

    try {

      final notificationDateTime = task.notificationTime ?? task.dueDate;

      final now = DateTime.now();
      if (notificationDateTime.isBefore(now) && 
          (task.repeatType == null || task.repeatType == 'none')) {
        return;
      }

      final notificationId = task.id != null 
          ? task.id!.hashCode.abs() 
          : DateTime.now().millisecondsSinceEpoch % 2147483647;

      if (task.repeatType == 'daily') {

        await _scheduleDailyRepeatingNotification(
          notificationId,
          task.title,
          task.description,
          notificationDateTime,
        );
      } else if (task.repeatType == 'weekly') {

        await _scheduleWeeklyRepeatingNotification(
          notificationId,
          task.title,
          task.description,
          notificationDateTime,
          task.repeatDays,
        );
      } else {

        await _scheduleOneTimeNotification(
          notificationId,
          task.title,
          task.description,
          notificationDateTime,
        );
      }
    } catch (e) {
      print('Error scheduling notification: $e');
    }
  }

  Future<void> _scheduleOneTimeNotification(
    int id,
    String title,
    String description,
    DateTime scheduledDate,
  ) async {
    try {
      if (!_initialized) {
        await initialize();
      }

      final now = DateTime.now();
      if (scheduledDate.isBefore(now)) {
        print('Scheduled date is in the past, skipping notification');
        return;
      }

      final scheduledDateTz = tz.TZDateTime.from(scheduledDate, tz.local);

      final nowTz = tz.TZDateTime.now(tz.UTC);
      if (scheduledDateTz.isBefore(nowTz)) {
        print('Scheduled timezone date is in the past, skipping notification');
        return;
      }

      await _notifications.zonedSchedule(
        id,
        title,
        description.isEmpty ? 'Task due now' : description,
        scheduledDateTz,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'task_notifications',
            'Task Notifications',
            channelDescription: 'Notifications for task reminders',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: id.toString(),
      );

      print('Notification scheduled successfully: ID: $id, Time: $scheduledDateTz (${scheduledDateTz.toLocal()})');
    } catch (e) {
      print('Error scheduling one-time notification: $e');
      rethrow;
    }
  }

  Future<void> _scheduleDailyRepeatingNotification(
    int id,
    String title,
    String description,
    DateTime scheduledDate,
  ) async {
    try {

      final scheduledDateTz = tz.TZDateTime.from(scheduledDate, tz.local);

      final now = DateTime.now();
      final endDate = now.add(const Duration(days: 365));

      int dayOffset = 0;
      while (scheduledDateTz.add(Duration(days: dayOffset)).isBefore(
          tz.TZDateTime.from(endDate, tz.local))) {
        final notificationDate = scheduledDateTz.add(Duration(days: dayOffset));

        if (notificationDate.isAfter(tz.TZDateTime.now(tz.local))) {
          await _notifications.zonedSchedule(
            id + dayOffset, // Unique ID for each day
            title,
            description.isEmpty ? 'Daily task reminder' : description,
            notificationDate,
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'task_notifications',
                'Task Notifications',
                channelDescription: 'Notifications for task reminders',
                importance: Importance.high,
                priority: Priority.high,
                icon: '@mipmap/ic_launcher',
              ),
              iOS: DarwinNotificationDetails(
                presentAlert: true,
                presentBadge: true,
                presentSound: true,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            payload: '$id-$dayOffset',
          );
        }
        dayOffset++;
      }
    } catch (e) {
      print('Error scheduling daily repeating notification: $e');
    }
  }

  Future<void> _scheduleWeeklyRepeatingNotification(
    int id,
    String title,
    String description,
    DateTime scheduledDate,
    String? repeatDays,
  ) async {
    try {
      if (repeatDays == null || repeatDays.isEmpty) {
        return;
      }

      final selectedDays = _parseRepeatDays(repeatDays);

      final now = DateTime.now();
      final endDate = now.add(const Duration(days: 365));

      int weekOffset = 0;
      while (weekOffset < 52) {
        for (int dayIndex = 0; dayIndex < 7; dayIndex++) {
          if (selectedDays[dayIndex]) {

            final baseDate = scheduledDate.add(Duration(days: weekOffset * 7));
            final targetWeekday = dayIndex + 1; // Convert to 1-7 (Monday-Sunday)

            int daysToAdd = (targetWeekday - baseDate.weekday) % 7;
            if (daysToAdd < 0) daysToAdd += 7;
            
            final notificationDate = baseDate.add(Duration(days: daysToAdd));
            final notificationDateTz = tz.TZDateTime.from(notificationDate, tz.local);

            if (notificationDateTz.isAfter(tz.TZDateTime.now(tz.local)) &&
                notificationDateTz.isBefore(tz.TZDateTime.from(endDate, tz.local))) {
              final uniqueId = id + (weekOffset * 10) + dayIndex;
              
              await _notifications.zonedSchedule(
                uniqueId,
                title,
                description.isEmpty ? 'Weekly task reminder' : description,
                notificationDateTz,
                const NotificationDetails(
                  android: AndroidNotificationDetails(
                    'task_notifications',
                    'Task Notifications',
                    channelDescription: 'Notifications for task reminders',
                    importance: Importance.high,
                    priority: Priority.high,
                    icon: '@mipmap/ic_launcher',
                  ),
                  iOS: DarwinNotificationDetails(
                    presentAlert: true,
                    presentBadge: true,
                    presentSound: true,
                  ),
                ),
                androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
                uiLocalNotificationDateInterpretation:
                    UILocalNotificationDateInterpretation.absoluteTime,
                payload: '$id-$weekOffset-$dayIndex',
              );
            }
          }
        }
        weekOffset++;
      }
    } catch (e) {
      print('Error scheduling weekly repeating notification: $e');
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

  Future<void> cancelTaskNotification(Task task) async {
    try {
      if (task.id != null) {
        final notificationId = task.id!.hashCode.abs();

        await _notifications.cancel(notificationId);

        if (task.repeatType == 'daily') {

          for (int i = 0; i < 365; i++) {
            await _notifications.cancel(notificationId + i);
          }
        } else if (task.repeatType == 'weekly') {

          for (int week = 0; week < 52; week++) {
            for (int day = 0; day < 7; day++) {
              await _notifications.cancel(notificationId + (week * 10) + day);
            }
          }
        }
      }
    } catch (e) {
      print('Error canceling notification: $e');
    }
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      if (!_initialized) {
        await initialize();
      }
      return await _notifications.pendingNotificationRequests();
    } catch (e) {
      print('Error getting pending notifications: $e');
      return [];
    }
  }
}


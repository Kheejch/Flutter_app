import 'package:flutter/material.dart';
import '../services/theme_service.dart';
import '../services/export_service.dart';
import '../services/notification_service.dart';
import '../services/task_service.dart';
import '../models/task.dart';
 
class SettingsScreen extends StatefulWidget {
  final ThemeService? themeService;
  
  const SettingsScreen({super.key, this.themeService});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedSound = 'Default';
  final ExportService _exportService = ExportService();
  bool _isExporting = false;
  bool _isSchedulingNotifications = false;

  final List<String> _notificationSounds = [
    'Default',
    'Gentle',
    'Alert',
    'Chime',
    'Bell',
  ];

  @override
  void initState() {
    super.initState();

    _loadPreferences();
  }

  Future<void> _loadPreferences() async {

  }

  @override
  Widget build(BuildContext context) {
    final themeService = widget.themeService;
    final isDarkMode = themeService?.isDarkMode ?? 
        (Theme.of(context).brightness == Brightness.dark);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: ListView(
        children: [

          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Appearance',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Switch between light and dark theme'),
                  value: isDarkMode,
                  onChanged: themeService != null
                      ? (value) async {
                          if (value) {
                            await themeService.setThemeMode(ThemeMode.dark);
                          } else {
                            await themeService.setThemeMode(ThemeMode.light);
                          }
                        }
                      : null,
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('System Default'),
                  subtitle: const Text('Follow system theme'),
                  trailing: Radio<ThemeMode>(
                    value: ThemeMode.system,
                    groupValue: themeService?.themeMode ?? ThemeMode.system,
                    onChanged: themeService != null
                        ? (value) async {
                            if (value != null) {
                              await themeService.setThemeMode(value);
                            }
                          }
                        : null,
                  ),
                  onTap: themeService != null
                      ? () async {
                          await themeService.setThemeMode(ThemeMode.system);
                        }
                      : null,
                ),
                ListTile(
                  title: const Text('Light Mode'),
                  subtitle: const Text('Always use light theme'),
                  trailing: Radio<ThemeMode>(
                    value: ThemeMode.light,
                    groupValue: themeService?.themeMode ?? ThemeMode.system,
                    onChanged: themeService != null
                        ? (value) async {
                            if (value != null) {
                              await themeService.setThemeMode(value);
                            }
                          }
                        : null,
                  ),
                  onTap: themeService != null
                      ? () async {
                          await themeService.setThemeMode(ThemeMode.light);
                        }
                      : null,
                ),
                ListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Always use dark theme'),
                  trailing: Radio<ThemeMode>(
                    value: ThemeMode.dark,
                    groupValue: themeService?.themeMode ?? ThemeMode.system,
                    onChanged: themeService != null
                        ? (value) async {
                            if (value != null) {
                              await themeService.setThemeMode(value);
                            }
                          }
                        : null,
                  ),
                  onTap: themeService != null
                      ? () async {
                          await themeService.setThemeMode(ThemeMode.dark);
                        }
                      : null,
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Export Tasks',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.surface,
                  Theme.of(context).colorScheme.surface.withOpacity(0.95),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.green.withOpacity(0.15),
                          Colors.green.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('CSV', style: TextStyle(color: Colors.green)),
                  ),
                  title: const Text(
                    'Export to CSV',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Export all tasks as CSV file'),
                  trailing: _isExporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onTap: _isExporting ? null : () => _exportToCSV(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.red.withOpacity(0.15),
                          Colors.red.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('PDF', style: TextStyle(color: Colors.red)),
                  ),
                  title: const Text(
                    'Export to PDF',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Export all tasks as PDF document'),
                  trailing: _isExporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onTap: _isExporting ? null : () => _exportToPDF(),
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Notifications',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Notification Sound'),
                  subtitle: Text('Current: $_selectedSound'),
                  onTap: () {
                    _showSoundPicker();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue.withOpacity(0.15),
                          Colors.blue.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.notifications_active, color: Colors.blue),
                  ),
                  title: const Text(
                    'Test Notification',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Send a test notification in 5 seconds'),
                  onTap: _testNotification,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.orange.withOpacity(0.15),
                          Colors.orange.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.list, color: Colors.orange),
                  ),
                  title: const Text(
                    'View Pending Notifications',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('See all scheduled notifications'),
                  onTap: _viewPendingNotifications,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.purple.withOpacity(0.15),
                          Colors.purple.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _isSchedulingNotifications
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.purple,
                            ),
                          )
                        : const Icon(Icons.notifications_active, color: Colors.purple),
                  ),
                  title: const Text(
                    'Schedule Notifications for All Tasks',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Schedule notifications for all existing tasks in database'),
                  onTap: _isSchedulingNotifications ? null : _scheduleAllTaskNotifications,
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'About',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const ListTile(
              title: Text('App Version'),
              subtitle: Text('1.0.0'),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const ListTile(
              title: Text('About'),
              subtitle: Text('Task Management App\nDeveloped with Flutter'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportToCSV() async {
    setState(() {
      _isExporting = true;
    });

    try {
      await _exportService.exportAndShareCSV();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(width: 8),
                Text('Tasks exported to CSV successfully!'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final errorMessage = e.toString().contains('MissingPluginException')
            ? 'Please restart the app after installing plugins. Error: $e'
            : 'Failed to export CSV: $e';
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const SizedBox(width: 8),
                Expanded(
                  child: Text(errorMessage),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<void> _exportToPDF() async {
    setState(() {
      _isExporting = true;
    });

    try {
      await _exportService.exportAndSharePDF();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(width: 8),
                Text('Tasks exported to PDF successfully!'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final errorMessage = e.toString().contains('MissingPluginException')
            ? 'Please restart the app after installing plugins. Error: $e'
            : 'Failed to export PDF: $e';
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const SizedBox(width: 8),
                Expanded(
                  child: Text(errorMessage),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<void> _testNotification() async {
    try {
      final notificationService = NotificationService();
      await notificationService.initialize();

      final testDate = DateTime.now().add(const Duration(seconds: 5));

      final testTask = Task(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Test Notification',
        description: 'This is a test notification to verify the notification system is working correctly.',
        dueDate: testDate,
        notificationTime: testDate,
      );
      
      await notificationService.scheduleTaskNotification(testTask);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test notification scheduled! You will receive it in 5 seconds.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error scheduling test notification: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _viewPendingNotifications() async {
    try {
      final notificationService = NotificationService();

      if (!notificationService.isInitialized) {
        await notificationService.initialize();
      }
      
      final pending = await notificationService.getPendingNotifications();
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Pending Notifications (${pending.length})'),
            content: SizedBox(
              width: double.maxFinite,
              child: pending.isEmpty
                  ? const Text('No pending notifications')
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: pending.length,
                      itemBuilder: (context, index) {
                        final notif = pending[index];
                        return ListTile(
                          title: Text(notif.title ?? 'No title'),
                          subtitle: Text(
                            'ID: ${notif.id}\nBody: ${notif.body ?? 'No body'}',
                          ),
                          dense: true,
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error getting pending notifications: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _scheduleAllTaskNotifications() async {
    setState(() {
      _isSchedulingNotifications = true;
    });

    try {
      final notificationService = NotificationService();
      if (!notificationService.isInitialized) {
        await notificationService.initialize();
      }

      final taskService = TaskService();
      final allTasks = await taskService.getAllTasksFuture();
      
      int scheduledCount = 0;
      int skippedCount = 0;
      int errorCount = 0;

      for (var task in allTasks) {
        try {

          if (task.completed) {
            skippedCount++;
            continue;
          }

          await notificationService.scheduleTaskNotification(task);
          scheduledCount++;
        } catch (e) {
          print('Error scheduling notification for task ${task.id}: $e');
          errorCount++;
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Notifications scheduled!\n'
              'Scheduled: $scheduledCount\n'
              'Skipped (completed): $skippedCount\n'
              'Errors: $errorCount',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error scheduling notifications: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSchedulingNotifications = false;
        });
      }
    }
  }

  void _showSoundPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Notification Sound',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ..._notificationSounds.map((sound) {
                return RadioListTile<String>(
                  title: Text(sound),
                  value: sound,
                  groupValue: _selectedSound,
                  onChanged: (value) {
                    setState(() {
                      _selectedSound = value!;
                    });
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Notification sound set to: $value'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }
}

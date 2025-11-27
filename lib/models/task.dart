import 'package:cloud_firestore/cloud_firestore.dart';

class Subtask {
  final String id;
  final String title;
  final bool isCompleted;

  Subtask({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  factory Subtask.fromMap(Map<String, dynamic> map) {
    try {
      return Subtask(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        isCompleted: map['isCompleted'] == true || map['isCompleted'] == 1,
      );
    } catch (e) {
      print('Error parsing Subtask: $e, data: $map');
      return Subtask(id: '', title: 'Error parsing subtask');
    }
  }
}

class Task {
  final String? id; // Firestore document ID
  final String title;
  final String description;
  final DateTime dueDate;
  final bool completed; // Changed from isCompleted to match Firestore
  final String? repeatType; // 'daily', 'weekly', 'none'
  final String? repeatDays; // JSON string for weekly days
  final List<Subtask> subtasks;
  final double progress; // 0.0 to 1.0
  final DateTime createdAt;
  final DateTime? notificationTime;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    this.completed = false,
    this.repeatType,
    this.repeatDays,
    List<Subtask>? subtasks,
    this.progress = 0.0,
    DateTime? createdAt,
    this.notificationTime,
  })  : subtasks = subtasks ?? [],
        createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? completed,
    String? repeatType,
    String? repeatDays,
    List<Subtask>? subtasks,
    double? progress,
    DateTime? createdAt,
    DateTime? notificationTime,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      completed: completed ?? this.completed,
      repeatType: repeatType ?? this.repeatType,
      repeatDays: repeatDays ?? this.repeatDays,
      subtasks: subtasks ?? this.subtasks,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
      notificationTime: notificationTime ?? this.notificationTime,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'completed': completed,
      'repeatType': repeatType ?? 'none',
      'repeatDays': repeatDays,
      'subtasks': subtasks.map((subtask) => subtask.toMap()).toList(),
      'progress': progress,
      'createdAt': createdAt.toIso8601String(),
      'notificationTime': notificationTime?.toIso8601String(),
    };
  }

  factory Task.fromFirestore(String id, Map<String, dynamic> data) {
    try {

      DateTime? _parseDateTime(dynamic value) {
        if (value == null) return null;

        if (value is Timestamp) {
          return value.toDate();
        }

        if (value is Map) {
          if (value.containsKey('seconds')) {
            final seconds = value['seconds'] as int? ?? 0;
            final nanoseconds = value['nanoseconds'] as int? ?? 0;
            return DateTime.fromMillisecondsSinceEpoch(
              seconds * 1000 + (nanoseconds ~/ 1000000),
              isUtc: true,
            ).toLocal();
          }
        }

        if (value is String) {
          try {
            return DateTime.parse(value);
          } catch (e) {
            return null;
          }
        }
        
        return null;
      }

      DateTime dueDate = _parseDateTime(data['dueDate']) ?? DateTime.now();

      DateTime createdAt = _parseDateTime(data['createdAt']) ?? DateTime.now();

      DateTime? notificationTime = _parseDateTime(data['notificationTime']);

      bool completed = false;
      if (data['completed'] != null) {
        if (data['completed'] is bool) {
          completed = data['completed'] as bool;
        } else if (data['completed'] is int) {
          completed = (data['completed'] as int) == 1;
        } else if (data['completed'] is String) {
          completed = data['completed'].toString().toLowerCase() == 'true';
        }
      }

      double progress = 0.0;
      if (data['progress'] != null) {
        if (data['progress'] is num) {
          progress = (data['progress'] as num).toDouble();
        } else {
          progress = double.tryParse(data['progress'].toString()) ?? 0.0;
        }
      }

      List<Subtask> subtasks = [];
      if (data['subtasks'] != null && data['subtasks'] is List) {
        try {
          subtasks = (data['subtasks'] as List)
              .map((item) {
                if (item is Map<String, dynamic>) {
                  return Subtask.fromMap(item);
                }
                return null;
              })
              .where((subtask) => subtask != null)
              .cast<Subtask>()
              .toList();
        } catch (e) {
          print('Error parsing subtasks: $e');
        }
      }

      return Task(
        id: id,
        title: data['title']?.toString() ?? '',
        description: data['description']?.toString() ?? '',
        dueDate: dueDate,
        completed: completed,
        repeatType: data['repeatType']?.toString(),
        repeatDays: data['repeatDays']?.toString(),
        subtasks: subtasks,
        progress: progress,
        createdAt: createdAt,
        notificationTime: notificationTime,
      );
    } catch (e, stackTrace) {
      print('Error parsing Task from Firestore: $e');
      print('Stack trace: $stackTrace');
      print('Data: $data');

      return Task(
        id: id,
        title: data['title']?.toString() ?? 'Error parsing task',
        description: data['description']?.toString() ?? '',
        dueDate: DateTime.now(),
        completed: false,
      );
    }
  }

  bool get isCompleted => completed;

  Map<String, dynamic> toMap() {
    return toFirestore();
  }

  factory Task.fromMap(Map<String, dynamic> map, {String? id}) {
    return Task.fromFirestore(id ?? '', map);
  }
}

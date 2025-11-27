import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'taskd'; // Collection name as specified

  Stream<List<Task>> getAllTasks() {
    return _firestore
        .collection(_collectionName)
        .snapshots()
        .map((snapshot) {
      try {
        final tasks = snapshot.docs
            .map((doc) {
              try {
                return Task.fromFirestore(doc.id, doc.data());
              } catch (e) {
                print('Error parsing task ${doc.id}: $e');
                return null;
              }
            })
            .where((task) => task != null)
            .cast<Task>()
            .toList();

        tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return tasks;
      } catch (e) {
        print('Error in getAllTasks: $e');
        return <Task>[];
      }
    });
  }

  Stream<List<Task>> getTodayTasks() {
    return _firestore
        .collection(_collectionName)
        .where('completed', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
      try {
        final now = DateTime.now();
        final todayDate = DateTime(now.year, now.month, now.day);
        
        final allTasks = snapshot.docs
            .map((doc) {
              try {
                return Task.fromFirestore(doc.id, doc.data());
              } catch (e) {
                print('Error parsing task ${doc.id}: $e');
                return null;
              }
            })
            .where((task) => task != null)
            .cast<Task>()
            .toList();

        final todayTasks = allTasks.where((task) {
          try {
            final taskDate = DateTime(
              task.dueDate.year,
              task.dueDate.month,
              task.dueDate.day,
            );
            return taskDate.isAtSameMomentAs(todayDate);
          } catch (e) {
            print('Error filtering task date: $e');
            return false;
          }
        }).toList();

        todayTasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        return todayTasks;
      } catch (e) {
        print('Error in getTodayTasks: $e');
        return <Task>[];
      }
    });
  }

  Stream<List<Task>> getCompletedTasks() {
    return _firestore
        .collection(_collectionName)
        .where('completed', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      try {
        final tasks = snapshot.docs
            .map((doc) {
              try {
                return Task.fromFirestore(doc.id, doc.data());
              } catch (e) {
                print('Error parsing task ${doc.id}: $e');
                return null;
              }
            })
            .where((task) => task != null)
            .cast<Task>()
            .toList();

        tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return tasks;
      } catch (e) {
        print('Error in getCompletedTasks: $e');
        return <Task>[];
      }
    });
  }

  Stream<List<Task>> getRepeatedTasks() {
    return _firestore
        .collection(_collectionName)
        .where('repeatType', whereIn: ['daily', 'weekly'])
        .snapshots()
        .map((snapshot) {
      try {
        final tasks = snapshot.docs
            .map((doc) {
              try {
                return Task.fromFirestore(doc.id, doc.data());
              } catch (e) {
                print('Error parsing task ${doc.id}: $e');
                return null;
              }
            })
            .where((task) => task != null)
            .cast<Task>()
            .toList();

        tasks.sort((a, b) {
          final typeCompare = (a.repeatType ?? '').compareTo(b.repeatType ?? '');
          if (typeCompare != 0) return typeCompare;
          return b.createdAt.compareTo(a.createdAt);
        });
        return tasks;
      } catch (e) {
        print('Error in getRepeatedTasks: $e');
        return <Task>[];
      }
    });
  }

  Future<String> addTask(Task task) async {
    try {
      final docRef = await _firestore
          .collection(_collectionName)
          .add(task.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add task: $e');
    }
  }

  Future<void> updateTask(Task task) async {
    if (task.id == null) {
      throw Exception('Task ID is required for update');
    }
    try {
      await _firestore
          .collection(_collectionName)
          .doc(task.id)
          .update(task.toFirestore());
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _firestore.collection(_collectionName).doc(taskId).delete();
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }

  Future<void> markAsCompleted(String taskId, bool completed) async {
    try {
      await _firestore.collection(_collectionName).doc(taskId).update({
        'completed': completed,
      });
    } catch (e) {
      throw Exception('Failed to update task completion: $e');
    }
  }

  Future<void> updateProgress(String taskId, double progress) async {
    try {
      await _firestore.collection(_collectionName).doc(taskId).update({
        'progress': progress,
      });
    } catch (e) {
      throw Exception('Failed to update task progress: $e');
    }
  }

  Future<Task?> getTaskById(String taskId) async {
    try {
      final doc = await _firestore.collection(_collectionName).doc(taskId).get();
      if (doc.exists) {
        return Task.fromFirestore(doc.id, doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get task: $e');
    }
  }

  Future<List<Task>> getAllTasksFuture() async {
    try {
      final snapshot = await _firestore.collection(_collectionName).get();
      final tasks = snapshot.docs
          .map((doc) {
            try {
              return Task.fromFirestore(doc.id, doc.data());
            } catch (e) {
              print('Error parsing task ${doc.id}: $e');
              return null;
            }
          })
          .where((task) => task != null)
          .cast<Task>()
          .toList();

      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasks;
    } catch (e) {
      print('Error in getAllTasksFuture: $e');
      return <Task>[];
    }
  }
}

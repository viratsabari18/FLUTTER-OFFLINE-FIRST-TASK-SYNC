import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fieldforce_offline_first_app/data/models/queue_model.dart';
import 'package:fieldforce_offline_first_app/data/models/task_model.dart';
import 'package:fieldforce_offline_first_app/data/remote_api/firestore_service.dart';
import 'package:fieldforce_offline_first_app/sync/services/queue_service.dart';
import 'package:hive/hive.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class SyncManager {
  final QueueService _queueService = QueueService();
  final FirestoreService _firestoreService = FirestoreService();
  Timer? _syncTimer;
  String? _currentUserId;

  void start(String userId) {
    _currentUserId = userId;
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      await sync();
    });
  }

  void stop() {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  Future<void> sync() async {
    if (_currentUserId == null) return;

    bool hasInternet = await InternetConnectionChecker.instance.hasConnection;
    if (!hasInternet) return;

    List<QueueItem> items = _queueService.getAll();
    if (items.isEmpty) return;

    for (var item in items) {
      // Only sync items belonging to current user
      if (item.userId != _currentUserId) continue;

      try {
        switch (item.type) {
          case 'CREATE':
            await _firestoreService.createTask(item.data);
            break;
          case 'UPDATE':
            await _firestoreService.updateTask(item.data);
            break;
          case 'DELETE':
            await _firestoreService.deleteTask(item.id);
            break;
        }

        // Update sync status in local database
        if (item.type != 'DELETE') {
          final taskBox = Hive.box<Task>('tasks_${_currentUserId}');
          final task = taskBox.get(item.id);
          if (task != null) {
            task.isSynced = true;
            await taskBox.put(task.id, task);
          }
        }

        await _queueService.remove(item.id);
        print("Synced: ${item.type} - ${item.id}");
      } catch (e) {
        print("Failed to sync ${item.type} - ${item.id}: $e");
        break;
      }
    }
  }

  Future<void> fullSyncFromCloud() async {
    if (_currentUserId == null) return;

    bool hasInternet = await InternetConnectionChecker.instance.hasConnection;   if (!hasInternet) return;

    try {
      final cloudTasks = await _firestoreService.fetchAllTasks();
      final taskBox = Hive.box<Task>('tasks_${_currentUserId}');

      for (var taskData in cloudTasks) {
        final task = Task(
          id: taskData['id'],
          title: taskData['title'],
          description: taskData['description'],
          isCompleted: taskData['isCompleted'] ?? false,
          isSynced: true,
          userId: taskData['userId'],
          createdAt: (taskData['createdAt'] as Timestamp).toDate(),
          updatedAt: (taskData['updatedAt'] as Timestamp).toDate(),
        );
        await taskBox.put(task.id, task);
      }

      print('Full sync completed: ${cloudTasks.length} tasks synced');
    } catch (e) {
      print('Full sync failed: $e');
    }
  }
}

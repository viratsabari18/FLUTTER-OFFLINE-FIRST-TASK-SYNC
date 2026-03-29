import 'dart:async';
import 'package:fieldforce_offline_first_app/data/models/queue_model.dart';
import 'package:fieldforce_offline_first_app/data/models/task_model.dart';
import 'package:fieldforce_offline_first_app/data/remote_api/firestore_service.dart';
import 'package:fieldforce_offline_first_app/sync/services/queue_service.dart';
import 'package:hive/hive.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class SyncManager {
  final QueueService _queueService = QueueService();
  final FirestoreService _firestoreService = FirestoreService();

  void start() {
    Timer.periodic(const Duration(seconds: 10), (_) async {
      await sync();
    });
  }

  Future<void> sync() async {
    bool hasInternet = await InternetConnectionChecker.instance.hasConnection;

    if (!hasInternet) return;

    List<QueueItem> items =
        _queueService.getAll()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (var item in items) {
      print("Queue size: ${items.length}");
      for (var i in items) {
        print("${i.type} - ${i.id}");
      }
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
          final taskBox = Hive.box<Task>('tasks');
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
}

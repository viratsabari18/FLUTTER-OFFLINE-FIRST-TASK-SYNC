// lib/presentation/controllers/task_controller.dart
import 'package:fieldforce_offline_first_app/data/models/queue_model.dart';
import 'package:fieldforce_offline_first_app/presentation/controllers/auth_controller.dart';
import 'package:fieldforce_offline_first_app/sync/services/queue_service.dart';
import 'package:fieldforce_offline_first_app/sync/services/sync_manager.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/local_db/hive_service.dart';
import '../../data/models/task_model.dart';

class TaskController extends GetxController {
  // Use singleton instances
  final HiveService hiveService = HiveService();
  final QueueService queueService = QueueService();
  final AuthController authController = Get.find<AuthController>();
  final SyncManager syncManager = SyncManager();

  var tasks = <Task>[].obs;
  var filteredTasks = <Task>[].obs;
  var searchQuery = ''.obs;
  var filterCompleted = false.obs;

  @override
  void onInit() {
    super.onInit();
    print('TaskController onInit called');
    // Listen to auth initialization
    ever(authController.isInitialized, (initialized) {
      print('Auth initialized changed: $initialized');
      if (initialized) {
        loadTasks();
      }
    });
    
    // Also try to load immediately if already initialized
    if (authController.isInitialized.value) {
      loadTasks();
    }
  }

  void loadTasks() {
    print('loadTasks called - HiveService isInitialized: ${hiveService.isInitialized}');
    
    if (hiveService.isInitialized) {
      tasks.value = hiveService.getTasks();
      applyFilters();
      print('Tasks loaded: ${tasks.length} tasks');
    } else {
      print('Hive service not initialized yet, waiting...');
      // Try again after a delay
      Future.delayed(const Duration(milliseconds: 500), () {
        if (hiveService.isInitialized) {
          loadTasks();
        } else {
          print('Still not initialized after delay');
        }
      });
    }
  }

  void applyFilters() {
    var filtered = tasks.where((task) {
      // Apply search filter
      if (searchQuery.value.isNotEmpty) {
        return task.title.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
            task.description.toLowerCase().contains(searchQuery.value.toLowerCase());
      }
      return true;
    }).where((task) {
      // Apply completion filter
      if (filterCompleted.value) {
        return task.isCompleted;
      }
      return true;
    }).toList();
    
    filteredTasks.value = filtered;
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  void toggleFilterCompleted() {
    filterCompleted.value = !filterCompleted.value;
    applyFilters();
  }

  void addTask(String title, String description) {
    print('addTask called - isInitialized: ${hiveService.isInitialized}');
    
    if (!hiveService.isInitialized) {
      print('Hive service not initialized yet');
      Get.snackbar(
        'Error',
        'Please wait, initializing...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
      return;
    }
    
    final userId = authController.getUserId();
    final now = DateTime.now();
    
    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      isCompleted: false,
      isSynced: false,
      userId: userId,
      createdAt: now,
      updatedAt: now,
    );

    hiveService.addTask(task);
    print('Task added to local storage');

    queueService.addToQueue(
      QueueItem(
        id: task.id, 
        type: 'CREATE', 
        data: {
          "id": task.id,
          "title": task.title,
          "description": task.description,
          "isCompleted": task.isCompleted,
          "userId": userId,
          "createdAt": now,
          "updatedAt": now,
        }, 
        createdAt: DateTime.now(),
        userId: userId,
      ),
    );
    print('Task added to sync queue');

    loadTasks();
    Get.snackbar(
      'Success',
      'Task added successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void updateTask(String id, String title, String description, bool isCompleted) {
    if (!hiveService.isInitialized) return;
    
    final existingTask = tasks.firstWhere((task) => task.id == id);
    
    final updatedTask = Task(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted,
      isSynced: false,
      userId: existingTask.userId,
      createdAt: existingTask.createdAt,
      updatedAt: DateTime.now(),
    );

    hiveService.updateTask(updatedTask);

    queueService.addToQueue(
      QueueItem(
        id: id, 
        type: 'UPDATE', 
        data: {
          "id": id,
          "title": title,
          "description": description,
          "isCompleted": isCompleted,
          "userId": existingTask.userId,
          "createdAt": existingTask.createdAt,
          "updatedAt": DateTime.now(),
        }, 
        createdAt: DateTime.now(),
        userId: authController.getUserId(),
      ),
    );

    loadTasks();
    Get.snackbar(
      'Success',
      'Task updated successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }

  void toggleTaskCompletion(String id) {
    final task = tasks.firstWhere((task) => task.id == id);
    updateTask(task.id, task.title, task.description, !task.isCompleted);
  }

  void deleteTask(String id) {
    if (!hiveService.isInitialized) return;
    
    final task = tasks.firstWhere((task) => task.id == id);
    
    // Remove from Hive
    hiveService.deleteTask(id);

    // Add to sync queue for deletion
    queueService.addToQueue(
      QueueItem(
        id: id, 
        type: 'DELETE', 
        data: {
          "id": id,
          "userId": task.userId,
        }, 
        createdAt: DateTime.now(),
        userId: authController.getUserId(),
      ),
    );

    loadTasks();
    Get.snackbar(
      'Success',
      'Task deleted successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }
  
  Future<void> manualSync() async {
    await syncManager.sync();
    loadTasks();
  }

  int get pendingTasksCount => tasks.where((task) => !task.isCompleted).length;
  int get completedTasksCount => tasks.where((task) => task.isCompleted).length;
}
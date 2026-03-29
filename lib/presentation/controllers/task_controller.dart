import 'package:fieldforce_offline_first_app/data/models/queue_model.dart';
import 'package:fieldforce_offline_first_app/sync/services/queue_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../data/local_db/hive_service.dart';
import '../../data/models/task_model.dart';

class TaskController extends GetxController {
  final HiveService hiveService = HiveService();
  final QueueService queueService = QueueService();

  var tasks = <Task>[].obs;
  var filteredTasks = <Task>[].obs;
  var searchQuery = ''.obs;
  var filterCompleted = false.obs;

  @override
  void onInit() {
    loadTasks();
    Hive.box<Task>('tasks').watch().listen((event) {
  loadTasks();
});
    super.onInit();
  }

  void loadTasks() {
    tasks.value = hiveService.getTasks();
    applyFilters();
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
    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      isCompleted: false,

      isSynced: false,
    );

    hiveService.addTask(task);

    queueService.addToQueue(
      QueueItem(
        id: task.id, 
        type: 'CREATE', 
        data: {
          "id": task.id,
          "title": task.title,
          "description": task.description,
          "isCompleted": task.isCompleted,
          "isSync":task.isSynced,
        }, 
        createdAt: DateTime.now(),
      ),
    );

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
    final existingTask = tasks.firstWhere((task) => task.id == id);
    
    final updatedTask = Task(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted,
      isSynced: false,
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
        }, 
        createdAt: DateTime.now(),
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
        }, 
        createdAt: DateTime.now(),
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

  int get pendingTasksCount => tasks.where((task) => !task.isCompleted).length;
  int get completedTasksCount => tasks.where((task) => task.isCompleted).length;
}
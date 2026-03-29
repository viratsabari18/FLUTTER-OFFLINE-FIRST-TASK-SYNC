// lib/data/local_db/hive_service.dart
import 'package:hive/hive.dart';
import '../models/task_model.dart';

class HiveService {
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();
  
  Box<Task>? _taskBox;
  String? _currentUserId;
  bool _isInitialized = false;
  
  bool get isInitialized => _isInitialized && _taskBox != null && _taskBox!.isOpen;
  
  Future<void> initBox(String userId) async {
    try {
      _currentUserId = userId;
      final boxName = 'tasks_$userId';
      
      // Close existing box if open
      if (_taskBox != null && _taskBox!.isOpen) {
        await _taskBox!.close();
      }
      
      // Open new box
      _taskBox = await Hive.openBox<Task>(boxName);
      _isInitialized = true;
      print('Initialized task box: $boxName, isInitialized: $_isInitialized');
    } catch (e) {
      print('Error initializing task box: $e');
      _isInitialized = false;
    }
  }
  
  Box<Task> get taskBox {
    if (!isInitialized) {
      throw Exception('Task box not initialized. Call initBox first with valid userId.');
    }
    return _taskBox!;
  }

  List<Task> getTasks() {
    if (!isInitialized) {
      print('getTasks called but not initialized');
      return [];
    }
    return taskBox.values.toList();
  }

  Future<void> addTask(Task task) async {
    if (!isInitialized) {
      print('addTask called but not initialized');
      return;
    }
    await taskBox.put(task.id, task);
  }

  Future<void> updateTask(Task task) async {
    if (!isInitialized) return;
    await taskBox.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    if (!isInitialized) return;
    await taskBox.delete(id);
  }

  Task? getTask(String id) {
    if (!isInitialized) return null;
    return taskBox.get(id);
  }
  
  Future<void> clearAllTasks() async {
    if (!isInitialized) return;
    await taskBox.clear();
  }
  
  Future<void> closeBox() async {
    if (_taskBox != null && _taskBox!.isOpen) {
      await _taskBox!.close();
    }
    _taskBox = null;
    _isInitialized = false;
    _currentUserId = null;
  }
}
import 'package:hive/hive.dart';
import '../models/task_model.dart';

class HiveService {
  final Box<Task> taskBox = Hive.box<Task>('tasks');

  List<Task> getTasks() => taskBox.values.toList();

  Future<void> addTask(Task task) async {
    await taskBox.put(task.id, task);
  }

  Future<void> updateTask(Task task) async {
    await taskBox.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    await taskBox.delete(id);
  }

  Task? getTask(String id) {
    return taskBox.get(id);
  }
}
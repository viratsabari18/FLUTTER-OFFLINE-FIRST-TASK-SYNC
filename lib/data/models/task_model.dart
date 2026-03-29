import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class Task {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  bool isCompleted;

  @HiveField(4)
  bool isSynced;

  Task({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.isSynced = false,
  });
}
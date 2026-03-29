import 'package:hive/hive.dart';

part 'queue_model.g.dart';

@HiveType(typeId: 1)
class QueueItem {
  @HiveField(0)
  String id;

  @HiveField(1)
  String type; // CREATE, UPDATE, DELETE

  @HiveField(2)
  Map<String, dynamic> data;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  String userId;

  QueueItem({
    required this.id,
    required this.type,
    required this.data,
    required this.createdAt,
    required this.userId,
  });
}
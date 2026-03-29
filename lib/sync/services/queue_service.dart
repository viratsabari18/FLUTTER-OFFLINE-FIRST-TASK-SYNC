import 'package:hive/hive.dart';
import '../../data/models/queue_model.dart';

class QueueService {
  final Box<QueueItem> box = Hive.box<QueueItem>('queueBox');

  List<QueueItem> getAll() => box.values.toList();

  Future<void> addToQueue(QueueItem item) async {
    await box.add(item);
  }

  Future<void> remove(String id) async {
    await box.delete(id);
  }
}
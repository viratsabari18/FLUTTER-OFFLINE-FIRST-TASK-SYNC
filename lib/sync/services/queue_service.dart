// lib/sync/services/queue_service.dart
import 'package:hive/hive.dart';
import '../../data/models/queue_model.dart';

class QueueService {
  static final QueueService _instance = QueueService._internal();
  factory QueueService() => _instance;
  QueueService._internal();
  
  Box<QueueItem>? _queueBox;
  String? _currentUserId;
  bool _isInitialized = false;
  
  bool get isInitialized => _isInitialized && _queueBox != null && _queueBox!.isOpen;
  
  Future<void> initBox(String userId) async {
    try {
      _currentUserId = userId;
      final boxName = 'queueBox_$userId';
      
      // Close existing box if open
      if (_queueBox != null && _queueBox!.isOpen) {
        await _queueBox!.close();
      }
      
      // Open new box
      _queueBox = await Hive.openBox<QueueItem>(boxName);
      _isInitialized = true;
      print('Initialized queue box: $boxName');
    } catch (e) {
      print('Error initializing queue box: $e');
      _isInitialized = false;
    }
  }
  
  Box<QueueItem> get box {
    if (!isInitialized) {
      throw Exception('Queue box not initialized. Call initBox first with valid userId.');
    }
    return _queueBox!;
  }

  List<QueueItem> getAll() {
    if (!isInitialized) return [];
    return box.values.toList();
  }

  Future<void> addToQueue(QueueItem item) async {
    if (!isInitialized) return;
    await box.put(item.id, item);
  }

  Future<void> remove(String id) async {
    if (!isInitialized) return;
    await box.delete(id);
  }
  
  Future<void> clearQueue() async {
    if (!isInitialized) return;
    await box.clear();
  }
  
  Future<void> closeBox() async {
    if (_queueBox != null && _queueBox!.isOpen) {
      await _queueBox!.close();
    }
    _queueBox = null;
    _isInitialized = false;
    _currentUserId = null;
  }
}
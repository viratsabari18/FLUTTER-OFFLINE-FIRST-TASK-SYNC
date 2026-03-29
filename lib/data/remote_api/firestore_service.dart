import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createTask(Map<String, dynamic> data) async {
    await _db.collection('tasks').doc(data['id']).set(data);
  }

 Future<void> updateTask(Map<String, dynamic> data) async {
  await _db.collection('tasks').doc(data['id']).set(
    data,
    SetOptions(merge: true),
  );
}

  Future<void> deleteTask(String id) async {
    await _db.collection('tasks').doc(id).delete();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  String get _userId => _auth.currentUser?.uid ?? '';
  
  CollectionReference get _userTasks => 
      _db.collection('users').doc(_userId).collection('tasks');

  Future<void> createTask(Map<String, dynamic> data) async {
    await _userTasks.doc(data['id']).set(data);
  }

  Future<void> updateTask(Map<String, dynamic> data) async {
    await _userTasks.doc(data['id']).update(data);
  }

  Future<void> deleteTask(String id) async {
    await _userTasks.doc(id).delete();
  }
  
  Future<List<Map<String, dynamic>>> fetchAllTasks() async {
    try {
      QuerySnapshot snapshot = await _userTasks.get();
      return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print('Error fetching tasks: $e');
      return [];
    }
  }
  
  Future<void> syncTasksToCloud(List<Map<String, dynamic>> tasks) async {
    final batch = _db.batch();
    
    for (var task in tasks) {
      final docRef = _userTasks.doc(task['id']);
      batch.set(docRef, task);
    }
    
    await batch.commit();
  }
}
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../models/task_model.dart';
import '../local/database_helper.dart';
import '../../controllers/task_controller.dart';

class SyncService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  
  String? _userId;
  StreamSubscription<QuerySnapshot>? _taskSubscription;
  bool _isSyncing = false;

  void startSync(String userId) async {
    _userId = userId;
    await migrateLocalDataToCloud(); // Migrate first
    _listenToCloudChanges();
  }

  void stopSync() {
    _userId = null;
    _taskSubscription?.cancel();
  }
  
  // Method to push local updates to cloud
  Future<void> syncLocalTaskToCloud(TaskModel task) async {
    if (_userId == null) return; // Not logged in, no sync
    if (_isSyncing) return; // Prevent infinite loop if update came from cloud
    
    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('tasks')
          .doc(task.id)
          .set(task.toFirestore(), SetOptions(merge: true));
    } catch (e) {
      print('Failed to sync to cloud: \$e');
    }
  }

  Future<void> migrateLocalDataToCloud() async {
    if (_userId == null) return;
    
    _isSyncing = true;
    try {
      final localTasks = await _dbHelper.getAllTasks();
      final batch = _firestore.batch();
      
      final tasksRef = _firestore.collection('users').doc(_userId).collection('tasks');
      
      for (var task in localTasks) {
        batch.set(tasksRef.doc(task.id), task.toFirestore(), SetOptions(merge: true));
      }
      
      await batch.commit();
      print('Migration completed');
    } catch (e) {
      print('Migration failed: \$e');
    } finally {
      _isSyncing = false;
    }
  }

  void _listenToCloudChanges() {
    if (_userId == null) return;

    _taskSubscription = _firestore
        .collection('users')
        .doc(_userId)
        .collection('tasks')
        .snapshots()
        .listen((snapshot) async {
      _isSyncing = true;
      try {
        for (var change in snapshot.docChanges) {
          final data = change.doc.data();
          if (data == null) continue;
          
          final cloudTask = TaskModel.fromFirestore(data);
          
          if (change.type == DocumentChangeType.added || change.type == DocumentChangeType.modified) {
            await _dbHelper.insertTask(cloudTask);
          } else if (change.type == DocumentChangeType.removed) {
            await _dbHelper.deleteTask(cloudTask.id);
          }
        }
        
        // Refresh local UI via TaskController
        if (Get.isRegistered<TaskController>()) {
           Get.find<TaskController>().loadTasks(syncOrigin: true);
        }
      } finally {
        _isSyncing = false;
      }
    });
  }
  
  Future<void> deleteCloudTask(String taskId) async {
     if (_userId == null) return;
     try {
       await _firestore.collection('users').doc(_userId).collection('tasks').doc(taskId).delete();
     } catch (e) {
        print('Delete from cloud failed \$e');
     }
  }
}

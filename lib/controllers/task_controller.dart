import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';
import '../data/local/database_helper.dart';
import '../data/sync/sync_service.dart';

class TaskController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  
  RxList<TaskModel> tasks = <TaskModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  Future<void> loadTasks({bool syncOrigin = false}) async {
    isLoading.value = true;
    try {
      final localTasks = await _dbHelper.getAllTasks();
      
      // Sort tasks by due date
      localTasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      
      tasks.assignAll(localTasks);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addTask(String title, String description, TaskPriority priority, String category, DateTime dueDate) async {
    final newTask = TaskModel(
      id: const Uuid().v4(),
      title: title,
      description: description,
      category: category,
      priority: priority,
      dueDate: dueDate,
      lastUpdated: DateTime.now(),
    );

    tasks.add(newTask);
    tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate)); // Keep list sorted internally
    
    await _dbHelper.insertTask(newTask);
    
    if (Get.isRegistered<SyncService>()) {
      Get.find<SyncService>().syncLocalTaskToCloud(newTask);
    }
  }

  Future<void> updateTask(TaskModel task) async {
    final updatedTask = task.copyWith(lastUpdated: DateTime.now());
    
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      tasks[index] = updatedTask;
    }
    
    await _dbHelper.updateTask(updatedTask);
    
    if (Get.isRegistered<SyncService>()) {
      Get.find<SyncService>().syncLocalTaskToCloud(updatedTask);
    }
  }

  Future<void> toggleTaskCompletion(TaskModel task) async {
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      lastUpdated: DateTime.now(),
    );
    await updateTask(updatedTask);
  }

  Future<void> deleteTask(String id) async {
    tasks.removeWhere((t) => t.id == id);
    await _dbHelper.deleteTask(id);
    
    if (Get.isRegistered<SyncService>()) {
      Get.find<SyncService>().deleteCloudTask(id);
    }
  }
}

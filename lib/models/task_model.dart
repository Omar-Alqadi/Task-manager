import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskPriority { low, medium, high }

class TaskModel {
  String id;
  String title;
  String description;
  String category;
  TaskPriority priority;
  DateTime dueDate;
  bool isCompleted;
  DateTime lastUpdated;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'General',
    this.priority = TaskPriority.medium,
    required this.dueDate,
    this.isCompleted = false,
    required this.lastUpdated,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority.index,
      'dueDate': dueDate.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      category: map['category'] ?? 'General',
      priority: TaskPriority.values[map['priority'] as int],
      dueDate: DateTime.parse(map['dueDate']),
      isCompleted: (map['isCompleted'] as int) == 1,
      lastUpdated: DateTime.parse(map['lastUpdated']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority.name,
      'dueDate': Timestamp.fromDate(dueDate),
      'isCompleted': isCompleted,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }

  factory TaskModel.fromFirestore(Map<String, dynamic> data) {
    return TaskModel(
      id: data['id'],
      title: data['title'],
      description: data['description'] ?? '',
      category: data['category'] ?? 'General',
      priority: TaskPriority.values.firstWhere(
            (e) => e.name == data['priority'],
        orElse: () => TaskPriority.medium,
      ),
      dueDate: (data['dueDate'] as Timestamp).toDate(),
      isCompleted: data['isCompleted'] ?? false,
      lastUpdated: (data['lastUpdated'] as Timestamp).toDate(),
    );
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    TaskPriority? priority,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? lastUpdated,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

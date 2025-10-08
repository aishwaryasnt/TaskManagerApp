import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String? description;

  @HiveField(2)
  String priority;

  @HiveField(3)
  DateTime dueDate;

  @HiveField(4)
  DateTime? reminder;

  @HiveField(5)
  List<String> subtasks;

  @HiveField(6)
  bool isSynced;

  @HiveField(7)
  String tag;

  @HiveField(8)
  String userId;

  TaskModel({
    required this.title,
    this.description,
    required this.priority,
    required this.dueDate,
    this.reminder,
    required this.subtasks,
    required this.isSynced,
    required this.tag,
    required this.userId,
  });

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'priority': priority,
    'dueDate': dueDate,
    'reminder': reminder,
    'subtasks': subtasks,
    'tag': tag,
    'userId': userId,
  };

  factory TaskModel.fromMap(Map<String, dynamic> map) => TaskModel(
    title: map['title'],
    description: map['description'],
    priority: map['priority'],
    dueDate: (map['dueDate'] as Timestamp).toDate(),
    reminder: map['reminder'] != null ? (map['reminder'] as Timestamp).toDate() : null,
    subtasks: List<String>.from(map['subtasks']),
    tag: map['tag'] ?? '',
    userId: map['userId'] ?? '',
    isSynced: true,
  );
}

import '../../data/models/task_model.dart';

class Task {
  final String id;
  final String title;
  final String description;
  final String assignedTo;
  final String assignedBy;
  final String area;
  final String priority;
  final String status;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final String? evidencePhotoUrl;
  final String? notes;
  final DateTime createdAt;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.assignedTo,
    required this.assignedBy,
    required this.area,
    required this.priority,
    required this.status,
    this.dueDate,
    this.completedAt,
    this.evidencePhotoUrl,
    this.notes,
    required this.createdAt,
  });

  factory Task.fromModel(TaskModel m) => Task(
        id: m.id,
        title: m.title,
        description: m.description,
        assignedTo: m.assignedTo,
        assignedBy: m.assignedBy,
        area: m.area,
        priority: m.priority,
        status: m.status,
        dueDate: m.dueDate,
        completedAt: m.completedAt,
        evidencePhotoUrl: m.evidencePhotoUrl,
        notes: m.notes,
        createdAt: m.createdAt,
      );
}

import 'package:json_annotation/json_annotation.dart';

part 'task_model.g.dart';

@JsonSerializable()
class TaskModel {
  final String id;
  final String title;
  final String description;
  final String assignedTo; // workerId
  final String assignedBy; // adminId
  final String area; // ganadería | palma | mantenimiento | administrativo | otro
  final String priority; // baja | media | alta | urgente
  final String status; // pendiente | en_progreso | completada | rechazada
  final DateTime? dueDate;
  final DateTime? completedAt;
  final String? evidencePhotoUrl;
  final String? notes;
  final DateTime createdAt;

  const TaskModel({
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

  factory TaskModel.fromJson(Map<String, dynamic> json) => _$TaskModelFromJson(json);
  Map<String, dynamic> toJson() => _$TaskModelToJson(this);
}

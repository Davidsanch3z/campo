// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaskModel _$TaskModelFromJson(Map<String, dynamic> json) => TaskModel(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  assignedTo: json['assignedTo'] as String,
  assignedBy: json['assignedBy'] as String,
  area: json['area'] as String,
  priority: json['priority'] as String,
  status: json['status'] as String,
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
  evidencePhotoUrl: json['evidencePhotoUrl'] as String?,
  notes: json['notes'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$TaskModelToJson(TaskModel instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'assignedTo': instance.assignedTo,
  'assignedBy': instance.assignedBy,
  'area': instance.area,
  'priority': instance.priority,
  'status': instance.status,
  'dueDate': instance.dueDate?.toIso8601String(),
  'completedAt': instance.completedAt?.toIso8601String(),
  'evidencePhotoUrl': instance.evidencePhotoUrl,
  'notes': instance.notes,
  'createdAt': instance.createdAt.toIso8601String(),
};

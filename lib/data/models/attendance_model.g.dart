// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceModel _$AttendanceModelFromJson(Map<String, dynamic> json) =>
    AttendanceModel(
      id: json['id'] as String,
      workerId: json['workerId'] as String,
      date: DateTime.parse(json['date'] as String),
      checkIn: json['checkIn'] == null
          ? null
          : DateTime.parse(json['checkIn'] as String),
      checkOut: json['checkOut'] == null
          ? null
          : DateTime.parse(json['checkOut'] as String),
      hoursWorked: (json['hoursWorked'] as num?)?.toDouble(),
      overtime: (json['overtime'] as num?)?.toDouble(),
      status: json['status'] as String,
    );

Map<String, dynamic> _$AttendanceModelToJson(AttendanceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'workerId': instance.workerId,
      'date': instance.date.toIso8601String(),
      'checkIn': instance.checkIn?.toIso8601String(),
      'checkOut': instance.checkOut?.toIso8601String(),
      'hoursWorked': instance.hoursWorked,
      'overtime': instance.overtime,
      'status': instance.status,
    };

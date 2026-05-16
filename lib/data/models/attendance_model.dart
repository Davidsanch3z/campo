import 'package:json_annotation/json_annotation.dart';

part 'attendance_model.g.dart';

@JsonSerializable()
class AttendanceModel {
  final String id;
  final String workerId;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final double? hoursWorked;
  final double? overtime;
  final String status; // presente | ausente | permiso

  const AttendanceModel({
    required this.id,
    required this.workerId,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.hoursWorked,
    this.overtime,
    required this.status,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) => _$AttendanceModelFromJson(json);
  Map<String, dynamic> toJson() => _$AttendanceModelToJson(this);
}

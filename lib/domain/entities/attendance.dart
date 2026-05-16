import '../../data/models/attendance_model.dart';

class Attendance {
  final String id;
  final String workerId;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final double? hoursWorked;
  final double? overtime;
  final String status;

  const Attendance({
    required this.id,
    required this.workerId,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.hoursWorked,
    this.overtime,
    required this.status,
  });

  factory Attendance.fromModel(AttendanceModel m) => Attendance(
        id: m.id,
        workerId: m.workerId,
        date: m.date,
        checkIn: m.checkIn,
        checkOut: m.checkOut,
        hoursWorked: m.hoursWorked,
        overtime: m.overtime,
        status: m.status,
      );
}

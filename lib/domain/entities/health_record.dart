import '../../data/models/health_record_model.dart';

class HealthRecord {
  final String id;
  final String type;
  final String description;
  final DateTime date;
  final String? product;
  final String? dose;
  final DateTime? nextDueDate;
  final String? appliedBy;

  const HealthRecord({
    required this.id,
    required this.type,
    required this.description,
    required this.date,
    this.product,
    this.dose,
    this.nextDueDate,
    this.appliedBy,
  });

  factory HealthRecord.fromModel(HealthRecordModel m) => HealthRecord(
        id: m.id,
        type: m.type,
        description: m.description,
        date: m.date,
        product: m.product,
        dose: m.dose,
        nextDueDate: m.nextDueDate,
        appliedBy: m.appliedBy,
      );
}

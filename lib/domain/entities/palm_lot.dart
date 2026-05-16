import '../../data/models/palm_lot_model.dart';

class PalmLot {
  final String id;
  final String lotNumber;
  final double hectares;
  final int plantCount;
  final String variety;
  final DateTime plantingDate;
  final String status;

  const PalmLot({
    required this.id,
    required this.lotNumber,
    required this.hectares,
    required this.plantCount,
    required this.variety,
    required this.plantingDate,
    required this.status,
  });

  factory PalmLot.fromModel(PalmLotModel m) => PalmLot(
        id: m.id,
        lotNumber: m.lotNumber,
        hectares: m.hectares,
        plantCount: m.plantCount,
        variety: m.variety,
        plantingDate: m.plantingDate,
        status: m.status,
      );
}

import '../../data/models/harvest_model.dart';

class Harvest {
  final String id;
  final DateTime date;
  final double weightTons;
  final double pricePerKg;
  final double totalValue;
  final String? destination;
  final String? registeredBy;

  const Harvest({
    required this.id,
    required this.date,
    required this.weightTons,
    required this.pricePerKg,
    required this.totalValue,
    this.destination,
    this.registeredBy,
  });

  factory Harvest.fromModel(HarvestModel m) => Harvest(
        id: m.id,
        date: m.date,
        weightTons: m.weightTons,
        pricePerKg: m.pricePerKg,
        totalValue: m.totalValue,
        destination: m.destination,
        registeredBy: m.registeredBy,
      );
}

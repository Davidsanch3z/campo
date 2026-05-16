import '../../data/models/transaction_model.dart';

class Transaction {
  final String id;
  final String type;
  final String category;
  final double amount;
  final String description;
  final DateTime date;
  final String paymentMethod;
  final String? reference;
  final String? registeredBy;

  const Transaction({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.description,
    required this.date,
    required this.paymentMethod,
    this.reference,
    this.registeredBy,
  });

  factory Transaction.fromModel(TransactionModel m) => Transaction(
        id: m.id,
        type: m.type,
        category: m.category,
        amount: m.amount,
        description: m.description,
        date: m.date,
        paymentMethod: m.paymentMethod,
        reference: m.reference,
        registeredBy: m.registeredBy,
      );
}

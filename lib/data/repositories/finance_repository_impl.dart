import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/finance_repository.dart';
import '../../domain/entities/transaction.dart' as domain;

class FinanceRepositoryImpl implements FinanceRepository {
  final FirebaseFirestore _firestore;

  FinanceRepositoryImpl({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<Either<Failure, List<domain.Transaction>>> watchTransactions({String? category, DateTime? from, DateTime? to}) async* {
    try {
      Query<Map<String, dynamic>> q = _firestore.collection('transactions');
      if (category != null) q = q.where('category', isEqualTo: category);
      if (from != null) q = q.where('date', isGreaterThanOrEqualTo: from);
      if (to != null) q = q.where('date', isLessThanOrEqualTo: to);
      await for (final snap in q.orderBy('date', descending: true).snapshots()) {
        final list = snap.docs.map((d) {
          final m = d.data();
          return domain.Transaction(
            id: d.id,
            type: m['type'] as String? ?? 'gasto',
            category: m['category'] as String? ?? '',
            amount: (m['amount'] as num?)?.toDouble() ?? 0.0,
            description: m['description'] as String? ?? '',
            date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
            paymentMethod: m['paymentMethod'] as String? ?? 'efectivo',
            reference: m['reference'] as String?,
            registeredBy: m['registeredBy'] as String?,
          );
        }).toList();
        yield Right(list);
      }
    } catch (e) {
      yield Left(Failure('Error leyendo transacciones: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> addTransaction(domain.Transaction tx) async {
    try {
      await _firestore.collection('transactions').add({
        'type': tx.type,
        'category': tx.category,
        'amount': tx.amount,
        'description': tx.description,
        'date': tx.date,
        'paymentMethod': tx.paymentMethod,
        'reference': tx.reference,
        'registeredBy': tx.registeredBy,
      });
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error registrando transacción: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Map<String, double>>> getMonthlySummary(int year, int month) async {
    try {
      final start = DateTime(year, month, 1);
      final end = DateTime(year, month + 1, 1).subtract(const Duration(milliseconds: 1));
      final snap = await _firestore.collection('transactions').where('date', isGreaterThanOrEqualTo: start).where('date', isLessThanOrEqualTo: end).get();
      double ingresos = 0.0;
      double gastos = 0.0;
      for (final d in snap.docs) {
        final m = d.data();
        final amt = (m['amount'] as num?)?.toDouble() ?? 0.0;
        if ((m['type'] as String?) == 'ingreso') ingresos += amt; else gastos += amt;
      }
      return Right({'ingresos': ingresos, 'gastos': gastos, 'balance': ingresos - gastos});
    } catch (e) {
      return Left(Failure('Error generando resumen mensual: ${e.toString()}'));
    }
  }
}

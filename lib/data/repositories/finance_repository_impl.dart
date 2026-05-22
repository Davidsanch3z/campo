import 'dart:async';
import 'package:uuid/uuid.dart';
import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../../domain/repositories/finance_repository.dart';
import '../../domain/entities/transaction.dart' as domain;
import '../local/database_helper.dart';

class FinanceRepositoryImpl implements FinanceRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final _uuid = const Uuid();
  
  final _txStreamController = StreamController<Either<Failure, List<domain.Transaction>>>.broadcast();

  FinanceRepositoryImpl();

  void _refreshTransactions() async {
    try {
      final data = await _dbHelper.queryAll('transactions');
      final list = data.map((d) => domain.Transaction(
        id: d['id'] as String,
        type: d['type'] as String,
        category: d['category'] as String,
        amount: (d['amount'] as num).toDouble(),
        description: d['description'] as String,
        date: DateTime.parse(d['date'] as String),
        paymentMethod: d['payment_method'] as String? ?? 'efectivo',
        reference: d['reference'] as String?,
      )).toList();
      _txStreamController.add(Right(list));
    } catch (e) {
      _txStreamController.add(Left(Failure('Error local: $e')));
    }
  }

  @override
  Stream<Either<Failure, List<domain.Transaction>>> watchTransactions({String? category, DateTime? from, DateTime? to}) {
    _refreshTransactions();
    return _txStreamController.stream;
  }

  Map<String, dynamic> _toLocalMap(domain.Transaction tx) => {
    'id': tx.id.isEmpty ? _uuid.v4() : tx.id,
    'type': tx.type,
    'category': tx.category,
    'amount': tx.amount,
    'description': tx.description,
    'date': tx.date.toIso8601String(),
    'payment_method': tx.paymentMethod,
    'reference': tx.reference,
    'sync_status': 'pending',
    'updated_at': DateTime.now().toIso8601String(),
  };

  @override
  Future<Either<Failure, void>> addTransaction(domain.Transaction tx) async {
    try {
      final data = _toLocalMap(tx);
      await _dbHelper.insert('transactions', data);
      await _dbHelper.addToSyncQueue('transactions', '/finance', 'POST', data);
      _refreshTransactions();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }

  @override
  Future<Either<Failure, Map<String, double>>> getMonthlySummary(int year, int month) async {
    try {
      final data = await _dbHelper.queryAll('transactions');
      double ingresos = 0.0;
      double gastos = 0.0;
      for (var d in data) {
        final date = DateTime.parse(d['date'] as String);
        if (date.year == year && date.month == month) {
          final amt = (d['amount'] as num).toDouble();
          if (d['type'] == 'ingreso') ingresos += amt; else gastos += amt;
        }
      }
      return Right({'ingresos': ingresos, 'gastos': gastos, 'balance': ingresos - gastos});
    } catch (e) {
      return Left(Failure('Error local: $e'));
    }
  }
}

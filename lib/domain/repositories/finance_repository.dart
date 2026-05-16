import '../../core/utils/either.dart';
import '../../core/error/failure.dart';
import '../entities/transaction.dart';

abstract class FinanceRepository {
  Stream<Either<Failure, List<Transaction>>> watchTransactions({String? category, DateTime? from, DateTime? to});
  Future<Either<Failure, void>> addTransaction(Transaction tx);
  Future<Either<Failure, Map<String, double>>> getMonthlySummary(int year, int month);
}

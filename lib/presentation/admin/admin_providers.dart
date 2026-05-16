import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/repositories/cattle_repository_impl.dart';
import '../../data/repositories/palm_repository_impl.dart';
import '../../data/repositories/finance_repository_impl.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';

final cattleRepoProvider = Provider((ref) => CattleRepositoryImpl());
final palmRepoProvider = Provider((ref) => PalmRepositoryImpl());
final financeRepoProvider = Provider((ref) => FinanceRepositoryImpl());
final taskRepoProvider = Provider((ref) => TaskRepositoryImpl());
final userRepoProvider = Provider((ref) => UserRepositoryImpl());

final totalAnimalsProvider = StreamProvider<int>((ref) {
  final repo = ref.read(cattleRepoProvider);
  return repo.watchAllCattle().map((either) => either.fold((f) => 0, (list) => list.length));
});

final hectaresActiveProvider = FutureProvider<double>((ref) async {
  final repo = ref.read(palmRepoProvider);
  double total = 0.0;
  await for (final either in repo.watchPalmLots()) {
    either.fold((f) => null, (lots) {
      total = lots.where((l) => l.status == 'activo').fold(0.0, (p, e) => p + e.hectares);
    });
    break;
  }
  return total;
});

final monthlySummaryProvider = FutureProvider<Map<String, double>>((ref) async {
  final repo = ref.read(financeRepoProvider);
  final now = DateTime.now();
  final res = await repo.getMonthlySummary(now.year, now.month);
  return res.fold((f) => {'ingresos': 0.0, 'gastos': 0.0, 'balance': 0.0}, (m) => m);
});

final tasksPendingTodayProvider = StreamProvider<int>((ref) {
  final repo = ref.read(taskRepoProvider);
  final todayStart = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  final todayEnd = todayStart.add(const Duration(days: 1)).subtract(const Duration(milliseconds: 1));
  return repo.watchAllTasks().map((either) => either.fold((f) => 0, (list) => list.where((t) => t.dueDate != null && t.dueDate!.isAfter(todayStart) && t.dueDate!.isBefore(todayEnd) && t.status == 'pendiente').length));
});

final activeWorkersProvider = StreamProvider<int>((ref) {
  final repo = ref.read(userRepoProvider);
  return repo.watchWorkers().map((either) => either.fold((f) => 0, (list) => list.where((u) => u.isActive).length));
});

// Provider para obtener resumen de 6 meses (ingresos/gastos) usado en la gráfica.
final last6MonthsSummaryProvider = FutureProvider<List<Map<String, double>>>((ref) async {
  final repo = ref.read(financeRepoProvider);
  final now = DateTime.now();
  final months = List.generate(6, (i) {
    final dt = DateTime(now.year, now.month - i, 1);
    return dt;
  }).reversed.toList();
  final results = <Map<String, double>>[];
  for (final dt in months) {
    final either = await repo.getMonthlySummary(dt.year, dt.month);
    either.fold((f) => results.add({'ingresos': 0.0, 'gastos': 0.0}), (m) => results.add({'ingresos': m['ingresos'] ?? 0.0, 'gastos': m['gastos'] ?? 0.0}));
  }
  return results;
});

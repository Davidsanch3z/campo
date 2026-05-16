import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import '../auth/auth_providers.dart';

final _taskRepoProvider = Provider((ref) => TaskRepositoryImpl());
final _attendanceRepoProvider = Provider((ref) => AttendanceRepositoryImpl());

class WorkerDashboardScreen extends ConsumerWidget {
  const WorkerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panel Trabajador')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder(
              future: ref.read(authControllerProvider).getCurrentUser(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Text('Cargando...');
                final either = (snapshot.data as dynamic);
                return either.fold((f) => Text('Error: ${f.message}'), (user) => Text('Hola, ${user.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)));
              },
            ),
            const SizedBox(height: 12),
            Row(children: [
              ElevatedButton.icon(onPressed: () async { final res = await ref.read(_attendanceRepoProvider).checkIn((await ref.read(authControllerProvider).getCurrentUser()).fold((_)=>'unknown', (u)=>u.uid)); res.fold((f) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message), backgroundColor: Colors.red)); }, (_) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Entrada registrada'), backgroundColor: Colors.green)); }); }, icon: const Icon(Icons.login), label: const Text('Marcar entrada')),
              const SizedBox(width: 12),
              ElevatedButton.icon(onPressed: () async { final res = await ref.read(_attendanceRepoProvider).checkOut((await ref.read(authControllerProvider).getCurrentUser()).fold((_)=>'unknown', (u)=>u.uid)); res.fold((f) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message), backgroundColor: Colors.red)); }, (_) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Salida registrada'), backgroundColor: Colors.green)); }); }, icon: const Icon(Icons.logout), label: const Text('Marcar salida')),
            ]),
            const SizedBox(height: 12),
            const Text('Tareas para hoy', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder(
                stream: (() async* {
                  final uidEither = await ref.read(authControllerProvider).getCurrentUser();
                  final uid = uidEither.fold((_)=>'unknown', (u)=>u.uid);
                  yield* ref.read(_taskRepoProvider).watchTasksForWorker(uid).map((e) => e);
                })(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final either = snapshot.data as dynamic;
                  return either.fold((f) => Center(child: Text('Error: ${f.message}')), (list) => ListView.builder(itemCount: list.length, itemBuilder: (context, idx) { final t = list[idx]; return ListTile(title: Text(t.title), subtitle: Text(t.area), trailing: Text(t.status)); }));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

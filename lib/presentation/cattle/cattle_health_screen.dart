import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/health_record.dart' as hr;
import 'cattle_providers.dart';

class CattleHealthScreen extends ConsumerWidget {
  final String animalId;
  const CattleHealthScreen({required this.animalId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(cattleHealthProvider(animalId));
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de salud')),
      body: recordsAsync.when(
        data: (list) => ListView.builder(itemCount: list.length, itemBuilder: (context, idx) { final r = list[idx]; return ListTile(title: Text(r.type), subtitle: Text('${r.description}\n${r.date.toLocal().toIso8601String().split('T').first}')); }),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e,_) => Center(child: Text('Error: ${e.toString()}')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final typeCtl = TextEditingController();
    final descCtl = TextEditingController();
    showDialog(context: context, builder: (context) {
      return AlertDialog(title: const Text('Agregar registro'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: typeCtl, decoration: const InputDecoration(labelText: 'Tipo')), TextField(controller: descCtl, decoration: const InputDecoration(labelText: 'Descripción'))]), actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')), ElevatedButton(onPressed: () async { final rec = hr.HealthRecord(id: DateTime.now().millisecondsSinceEpoch.toString(), type: typeCtl.text.trim(), description: descCtl.text.trim(), date: DateTime.now(), product: null, dose: null, nextDueDate: null, appliedBy: null); await ref.read(cattleControllerProvider).addHealthRecord(animalId, rec); Navigator.of(context).pop(); }, child: const Text('Agregar'))],); });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'cattle_providers.dart';
import '../../core/constants/routes.dart';

class CattleDetailScreen extends ConsumerWidget {
  final String id;
  const CattleDetailScreen({required this.id, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cattleAsync = ref.watch(cattleByIdProvider(id));
    return Scaffold(
      appBar: AppBar(title: const Text('Ficha Animal')),
      body: cattleAsync.when(
        data: (a) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.code, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Especie: ${a.species} · Raza: ${a.breed}'),
            const SizedBox(height: 8),
            Text('Sexo: ${a.sex} · Peso: ${a.weight} kg'),
            const SizedBox(height: 8),
            Text('Status: ${a.status} · Lote: ${a.lote ?? '-'}'),
            const SizedBox(height: 12),
            Row(children: [
              ElevatedButton(onPressed: () => Navigator.of(context).pushNamed('/cattle/${a.id}/edit'), child: const Text('Editar')),
              const SizedBox(width: 8),
              ElevatedButton(onPressed: () => Navigator.of(context).pushNamed('/cattle/${a.id}/health'), child: const Text('Historial de salud')),
              const SizedBox(width: 8),
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () async { await ref.read(cattleControllerProvider).deleteCattle(a.id); Navigator.of(context).pop(); }, child: const Text('Eliminar')),
            ])
          ]),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: ${e.toString()}')),
      ),
    );
  }
}

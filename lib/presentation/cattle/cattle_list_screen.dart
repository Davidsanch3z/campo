import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/cattle.dart';
import 'cattle_providers.dart';
import '../../core/constants/routes.dart';

class CattleListScreen extends ConsumerStatefulWidget {
  const CattleListScreen({super.key});

  @override
  ConsumerState<CattleListScreen> createState() => _CattleListScreenState();
}

class _CattleListScreenState extends ConsumerState<CattleListScreen> {
  String _search = '';
  String _speciesFilter = 'todos';
  String _statusFilter = 'todos';

  @override
  Widget build(BuildContext context) {
    final animalsAsync = ref.watch(cattleListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ganadería')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar por código, raza, lote'),
              onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
            ),
            const SizedBox(height: 8),
            Row(children: [
              DropdownButton<String>(value: _speciesFilter, items: const [DropdownMenuItem(value: 'todos', child: Text('Todas especies')), DropdownMenuItem(value: 'bovino', child: Text('Bovino')), DropdownMenuItem(value: 'equino', child: Text('Equino')), DropdownMenuItem(value: 'porcino', child: Text('Porcino')), DropdownMenuItem(value: 'otro', child: Text('Otro'))], onChanged: (v) => setState(() => _speciesFilter = v ?? 'todos')),
              const SizedBox(width: 12),
              DropdownButton<String>(value: _statusFilter, items: const [DropdownMenuItem(value: 'todos', child: Text('Todos')), DropdownMenuItem(value: 'activo', child: Text('Activo')), DropdownMenuItem(value: 'vendido', child: Text('Vendido')), DropdownMenuItem(value: 'muerto', child: Text('Muerto'))], onChanged: (v) => setState(() => _statusFilter = v ?? 'todos')),
            ]),
            const SizedBox(height: 8),
            Expanded(
              child: animalsAsync.when(
                data: (list) {
                  final filtered = list.where((a) {
                    final matchesSearch = _search.isEmpty || a.code.toLowerCase().contains(_search) || (a.breed.toLowerCase().contains(_search)) || (a.lote?.toLowerCase().contains(_search) ?? false);
                    final matchesSpecies = _speciesFilter == 'todos' || a.species == _speciesFilter;
                    final matchesStatus = _statusFilter == 'todos' || a.status == _statusFilter;
                    return matchesSearch && matchesSpecies && matchesStatus;
                  }).toList();
                  if (filtered.isEmpty) return const Center(child: Text('No se encontraron animales'));
                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final a = filtered[idx];
                      return ListTile(
                        leading: a.photoUrl != null ? CircleAvatar(backgroundImage: CachedNetworkImageProvider(a.photoUrl!)) : const CircleAvatar(child: Icon(Icons.pets)),
                        title: Text(a.code),
                        subtitle: Text('${a.species} · ${a.breed} · ${a.status}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).pushNamed(AppRoutes.cattleDetail.replaceFirst(':id', a.id)),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: ${e.toString()}')),
              ),
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed('/cattle/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

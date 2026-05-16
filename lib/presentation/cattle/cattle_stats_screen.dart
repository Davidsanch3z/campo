import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'cattle_providers.dart';

class CattleStatsScreen extends ConsumerWidget {
  const CattleStatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final animalsAsync = ref.watch(cattleListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Estadísticas Ganado')),
      body: animalsAsync.when(
        data: (list) {
          final bySpecies = <String,int>{};
          for (final a in list) {
            bySpecies[a.species] = (bySpecies[a.species] ?? 0) + 1;
          }
          final sections = bySpecies.entries.map((e) => PieChartSectionData(value: e.value.toDouble(), title: '${e.key} (${e.value})')).toList();
          return Padding(padding: const EdgeInsets.all(16), child: Card(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: SizedBox(height: 300, child: PieChart(PieChartData(sections: sections)))));
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e,_) => Center(child: Text('Error: ${e.toString()}')),
      ),
    );
  }
}

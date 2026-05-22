import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_routes.dart';

/// Pantalla de listado de ganado con búsqueda y filtros
class CattleListScreen extends StatefulWidget {
  const CattleListScreen({super.key});

  @override
  State<CattleListScreen> createState() => _CattleListScreenState();
}

class _CattleListScreenState extends State<CattleListScreen> {
  String _selectedFilter = 'Todos';
  final _searchController = TextEditingController();

  // Datos de ejemplo
  final List<Map<String, dynamic>> _animals = [
    {'code': 'BOV-001', 'breed': 'Brahman', 'species': 'bovino', 'weight': 420.0, 'age': 3, 'lot': 'Lote Norte', 'status': 'activo'},
    {'code': 'BOV-002', 'breed': 'Gyr', 'species': 'bovino', 'weight': 380.0, 'age': 2, 'lot': 'Lote Sur', 'status': 'activo'},
    {'code': 'BOV-003', 'breed': 'Angus', 'species': 'bovino', 'weight': 510.0, 'age': 4, 'lot': 'Lote Norte', 'status': 'activo'},
    {'code': 'EQU-001', 'breed': 'Criollo', 'species': 'equino', 'weight': 350.0, 'age': 5, 'lot': 'Potrero', 'status': 'activo'},
    {'code': 'BOV-004', 'breed': 'Holstein', 'species': 'bovino', 'weight': 480.0, 'age': 3, 'lot': 'Lote Central', 'status': 'vendido'},
    {'code': 'BOV-005', 'breed': 'Simmental', 'species': 'bovino', 'weight': 390.0, 'age': 2, 'lot': 'Lote Norte', 'status': 'activo'},
  ];

  final _filters = ['Todos', 'Bovinos', 'Equinos', 'Activos'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _speciesIconBg(String species) {
    switch (species) {
      case 'bovino':
        return AppColors.sky5;
      case 'equino':
        return const Color(0xFFF5F0FF);
      default:
        return AppColors.green4;
    }
  }

  Color _speciesIconColor(String species) {
    switch (species) {
      case 'bovino':
        return AppColors.sky;
      case 'equino':
        return const Color(0xFF7C3AED);
      default:
        return AppColors.fieldGreen;
    }
  }

  IconData _speciesIcon(String species) {
    switch (species) {
      case 'bovino':
        return TablerIcons.pig;
      case 'equino':
        return TablerIcons.horse_toy;
      default:
        return TablerIcons.paw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cloudWhite,
      appBar: AppBar(
        backgroundColor: AppColors.sky4,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(TablerIcons.arrow_left, size: 20),
          onPressed: () => context.go(AppRoutes.adminDashboard),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Inventario', style: AppTextStyles.h3),
            Text(
              '${_animals.length} animales',
              style: AppTextStyles.caption,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: () => context.go(AppRoutes.adminCattleNew),
              style: TextButton.styleFrom(
                side: const BorderSide(color: AppColors.sky3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(TablerIcons.plus, size: 14, color: AppColors.sky),
                  const SizedBox(width: 4),
                  Text(
                    'Nuevo',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.sky,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por código o raza...',
                prefixIcon: const Icon(TablerIcons.search, size: 18),
                filled: true,
                fillColor: AppColors.sky5,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10,
                ),
              ),
            ),
          ),

          // Filtros
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = filter),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.sky : AppColors.sky5,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.sky
                            : AppColors.surface2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        filter,
                        style: AppTextStyles.caption.copyWith(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textTertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Lista de animales
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _animals.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final animal = _animals[index];
                final weightRatio = (animal['weight'] as double) / 600;

                return GestureDetector(
                  onTap: () => context.go('/admin/cattle/${animal['code']}'),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Row(
                      children: [
                        // Ícono de especie
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: _speciesIconBg(animal['species']),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _speciesIcon(animal['species']),
                            color: _speciesIconColor(animal['species']),
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${animal['code']} — ${animal['breed']}',
                                style: AppTextStyles.bodyBold,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${animal['weight']}kg · ${animal['age']} años · ${animal['lot']}',
                                style: AppTextStyles.caption,
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: LinearProgressIndicator(
                                  value: weightRatio.clamp(0.0, 1.0),
                                  backgroundColor: AppColors.surface2,
                                  color: AppColors.sky,
                                  minHeight: 3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          TablerIcons.chevron_right,
                          size: 14,
                          color: AppColors.textHint,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go(AppRoutes.adminCattleNew),
        child: const Icon(TablerIcons.plus),
      ),
    );
  }
}

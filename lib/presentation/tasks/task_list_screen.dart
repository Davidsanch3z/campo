import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/section_header.dart';

/// Pantalla de listado de tareas con filtros por estado
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  String _selectedFilter = 'Todas';
  final _filters = ['Todas', 'Pendientes', 'En curso', 'Completadas'];

  final List<Map<String, dynamic>> _tasks = [
    {
      'title': 'Vacunación lote norte',
      'area': 'Ganadería',
      'assignee': 'Carlos M.',
      'priority': 'urgente',
      'status': 'pendiente',
      'dueDate': 'Hoy',
    },
    {
      'title': 'Fertilización Lote A2',
      'area': 'Palma',
      'assignee': 'Juan P.',
      'priority': 'alta',
      'status': 'en_progreso',
      'dueDate': 'Mañana',
    },
    {
      'title': 'Fumigación Lote B3',
      'area': 'Palma',
      'assignee': 'Pedro L.',
      'priority': 'media',
      'status': 'en_progreso',
      'dueDate': '18 may',
    },
    {
      'title': 'Reparar cerca sector este',
      'area': 'Mantenimiento',
      'assignee': 'Diego R.',
      'priority': 'baja',
      'status': 'completada',
      'dueDate': '15 may',
    },
    {
      'title': 'Revisar inventario insumos',
      'area': 'Administrativo',
      'assignee': 'Ana G.',
      'priority': 'baja',
      'status': 'pendiente',
      'dueDate': 'Sin fecha',
    },
    {
      'title': 'Pesaje lote central',
      'area': 'Ganadería',
      'assignee': 'Carlos M.',
      'priority': 'media',
      'status': 'completada',
      'dueDate': '14 may',
    },
  ];

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'urgente':
        return AppColors.danger;
      case 'alta':
        return AppColors.warning;
      case 'media':
        return AppColors.sky;
      default:
        return AppColors.fieldGreen;
    }
  }

  IconData _areaIcon(String area) {
    switch (area) {
      case 'Ganadería':
        return TablerIcons.pig;
      case 'Palma':
        return TablerIcons.plant_2;
      case 'Mantenimiento':
        return TablerIcons.tool;
      default:
        return TablerIcons.clipboard_list;
    }
  }

  Color _areaIconBg(String area) {
    switch (area) {
      case 'Ganadería':
        return AppColors.sky5;
      case 'Palma':
        return AppColors.green4;
      case 'Mantenimiento':
        return AppColors.warning.withOpacity(0.1);
      default:
        return AppColors.surface1;
    }
  }

  Color _areaIconColor(String area) {
    switch (area) {
      case 'Ganadería':
        return AppColors.sky;
      case 'Palma':
        return AppColors.fieldGreen;
      case 'Mantenimiento':
        return AppColors.warning;
      default:
        return AppColors.textTertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cloudWhite,
      appBar: AppBar(
        backgroundColor: AppColors.sky4,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(TablerIcons.arrow_left, size: 20),
          onPressed: () => context.go(AppRoutes.adminDashboard),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tareas', style: AppTextStyles.h3),
            Text('${_tasks.length} tareas', style: AppTextStyles.caption),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: () {},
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
                    'Nueva',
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
          // Filtros
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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

          // Lista
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: ListView.separated(
                itemCount: _tasks.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 0, indent: 60),
                itemBuilder: (context, index) {
                  final task = _tasks[index];
                  return ListRow(
                    iconBg: _areaIconBg(task['area']),
                    icon: _areaIcon(task['area']),
                    iconColor: _areaIconColor(task['area']),
                    title: task['title'],
                    subtitle:
                        '${task['area']} · ${task['assignee']} · ${task['dueDate']}',
                    badgeText: task['priority'].toString().toUpperCase(),
                    badgeColor: _priorityColor(task['priority']),
                    onTap: () {},
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(TablerIcons.plus),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/auth_providers.dart';

/// Panel principal del trabajador con tareas, registro y novedades
class WorkerDashboardScreen extends ConsumerStatefulWidget {
  const WorkerDashboardScreen({super.key});

  @override
  ConsumerState<WorkerDashboardScreen> createState() =>
      _WorkerDashboardScreenState();
}

class _WorkerDashboardScreenState extends ConsumerState<WorkerDashboardScreen> {
  int _currentIndex = 0;
  String _userName = '';
  String _userPosition = '';
  bool _isOnShift = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final result = await ref.read(authControllerProvider).getCurrentUser();
    result.fold((_) {}, (user) {
      if (mounted) {
        setState(() {
          _userName = user.name;
          _userPosition = user.position ?? 'Trabajador';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final initials = _userName.isNotEmpty
        ? _userName.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase()
        : 'T';

    return Scaffold(
      backgroundColor: AppColors.cloudWhite,
      appBar: AppBar(
        backgroundColor: AppColors.sky4,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.green3,
              child: Text(
                initials,
                style: AppTextStyles.bodyBold.copyWith(
                  color: const Color(0xFF27500A),
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _userName.isNotEmpty ? _userName : 'Cargando...',
                    style: AppTextStyles.h3,
                  ),
                  Text(_userPosition, style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (_isOnShift)
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.green3,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'EN TURNO',
                    style: AppTextStyles.label.copyWith(
                      color: const Color(0xFF27500A),
                      fontSize: 9,
                    ),
                  ),
                  Text(
                    'desde 6:00 am',
                    style: AppTextStyles.caption.copyWith(
                      color: const Color(0xFF3B6D11),
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Botón de registro ────────────────
            AppButton(
              text: 'Registrar salida — ${TimeOfDay.now().format(context)}',
              icon: TablerIcons.map_pin,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Salida registrada'),
                    backgroundColor: AppColors.fieldGreen,
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // ── Tareas de hoy ────────────────────
            const SectionHeader(title: 'Mis tareas de hoy'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Column(
                children: [
                  _TaskCardWidget(
                    title: 'Vacunación lote norte',
                    subtitle: 'Ganadería · 32 animales · Vence hoy',
                    priority: 'urgente',
                    status: 'pendiente',
                  ),
                  const Divider(height: 0, indent: 14, endIndent: 14),
                  _TaskCardWidget(
                    title: 'Fumigación Lote B3',
                    subtitle: 'Palma · 5.2 ha · Para mañana',
                    priority: 'alta',
                    status: 'en_progreso',
                  ),
                  const Divider(height: 0, indent: 14, endIndent: 14),
                  _TaskCardWidget(
                    title: 'Reparar cerca sector este',
                    subtitle: 'Mantenimiento · Sin fecha límite',
                    priority: 'baja',
                    status: 'completada',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Novedades reportadas ─────────────
            const SectionHeader(title: 'Novedades reportadas'),
            _NovedadTile(
              title: 'Novillo con cojera',
              subtitle: 'BOV-043 · Reportado hace 2h',
              onTap: () {},
            ),
            const SizedBox(height: 8),
            _NovedadTile(
              title: 'Plaga en hojas Lote A1',
              subtitle: 'Palma · Reportado ayer',
              onTap: () {},
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.border, width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() => _currentIndex = index);
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(TablerIcons.home),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(TablerIcons.list_check),
              label: 'Tareas',
            ),
            BottomNavigationBarItem(
              icon: Icon(TablerIcons.alert_triangle),
              label: 'Novedades',
            ),
            BottomNavigationBarItem(
              icon: Icon(TablerIcons.user),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget de tarea con botones de estado
class _TaskCardWidget extends StatefulWidget {
  final String title;
  final String subtitle;
  final String priority;
  final String status;

  const _TaskCardWidget({
    required this.title,
    required this.subtitle,
    required this.priority,
    required this.status,
  });

  @override
  State<_TaskCardWidget> createState() => _TaskCardWidgetState();
}

class _TaskCardWidgetState extends State<_TaskCardWidget> {
  late String _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.status;
  }

  Color _priorityColor() {
    switch (widget.priority) {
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con título y badge
          Row(
            children: [
              Expanded(
                child: Text(widget.title, style: AppTextStyles.bodyBold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _priorityColor().withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  widget.priority.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: _priorityColor(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(widget.subtitle, style: AppTextStyles.caption),
          const SizedBox(height: 10),

          // Botones de estado
          Row(
            children: [
              _StatusButton(
                label: 'Pendiente',
                isActive: _currentStatus == 'pendiente',
                bgColor: AppColors.surface1,
                activeColor: AppColors.textTertiary,
                onTap: () => setState(() => _currentStatus = 'pendiente'),
              ),
              const SizedBox(width: 6),
              _StatusButton(
                label: 'En curso',
                isActive: _currentStatus == 'en_progreso',
                bgColor: const Color(0xFFEBF4FD),
                activeColor: const Color(0xFF185FA5),
                onTap: () => setState(() => _currentStatus = 'en_progreso'),
              ),
              const SizedBox(width: 6),
              _StatusButton(
                label: 'Listo ✓',
                isActive: _currentStatus == 'completada',
                bgColor: AppColors.green4,
                activeColor: const Color(0xFF27500A),
                onTap: () => setState(() => _currentStatus = 'completada'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Botón de estado para tareas del trabajador
class _StatusButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color bgColor;
  final Color activeColor;
  final VoidCallback onTap;

  const _StatusButton({
    required this.label,
    required this.isActive,
    required this.bgColor,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: isActive
                ? Border.all(color: activeColor, width: 1.5)
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? activeColor : AppColors.textTertiary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tile de novedad reportada
class _NovedadTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NovedadTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.danger.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              TablerIcons.alert_triangle,
              color: AppColors.danger,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyBold),
                  Text(subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            Icon(
              TablerIcons.chevron_right,
              size: 14,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}

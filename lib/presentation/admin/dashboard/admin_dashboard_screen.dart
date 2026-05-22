import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/kpi_card.dart';
import '../../../core/widgets/list_row.dart';
import '../../../core/widgets/section_header.dart';
import '../../auth/auth_providers.dart';

/// Panel principal del administrador con KPIs, gráfica y tareas
class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _currentIndex = 0;
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final result = await ref.read(authControllerProvider).getCurrentUser();
    result.fold((_) {}, (user) {
      if (mounted) setState(() => _userName = user.name);
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Buenos días,';
    if (hour < 18) return 'Buenas tardes,';
    return 'Buenas noches,';
  }

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
    switch (index) {
      case 0:
        break; // ya estamos aquí
      case 1:
        context.go(AppRoutes.adminCattle);
        break;
      case 2:
        context.go(AppRoutes.adminPalm);
        break;
      case 3:
        context.go(AppRoutes.adminFinance);
        break;
      case 4:
        context.go(AppRoutes.adminTasks);
        break;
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getGreeting(),
              style: AppTextStyles.caption,
            ),
            Text(
              _userName.isNotEmpty ? _userName : 'Administrador',
              style: AppTextStyles.h3,
            ),
          ],
        ),
        actions: [
          // Notificaciones
          Stack(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(TablerIcons.bell, size: 22),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.danger,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          // Avatar
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.sky3,
              child: Text(
                _userName.isNotEmpty
                    ? _userName[0].toUpperCase()
                    : 'A',
                style: AppTextStyles.bodyBold.copyWith(
                  color: AppColors.sky,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── KPI Grid ──────────────────────────────
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.5,
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                KpiCard(
                  label: 'Animales',
                  value: '248',
                  trend: '↑ 3 este mes',
                  trendPositive: true,
                  accentColor: AppColors.sky,
                ),
                KpiCard(
                  label: 'Palma',
                  value: '42 ha',
                  trend: '8 lotes',
                  trendPositive: true,
                  accentColor: AppColors.fieldGreen,
                ),
                KpiCard(
                  label: 'Ingresos',
                  value: '\$18.4M',
                  trend: '↑ 12%',
                  trendPositive: true,
                  accentColor: AppColors.sky2,
                ),
                KpiCard(
                  label: 'Gastos',
                  value: '\$6.2M',
                  trend: '↑ 4%',
                  trendPositive: false,
                  accentColor: AppColors.warning,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Gráfica Ingresos vs Gastos ────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Ingresos vs Gastos', style: AppTextStyles.h3),
                      // Leyenda
                      Row(
                        children: [
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.sky,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text('Ing.', style: AppTextStyles.caption),
                          const SizedBox(width: 8),
                          Container(
                            width: 8, height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.warning,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text('Gas.', style: AppTextStyles.caption),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: 25,
                        barTouchData: BarTouchData(enabled: false),
                        titlesData: FlTitlesData(
                          show: true,
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  '${value.toInt()}M',
                                  style: AppTextStyles.caption.copyWith(fontSize: 9),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                const months = ['E', 'F', 'M', 'A', 'M'];
                                if (value.toInt() < months.length) {
                                  return Text(
                                    months[value.toInt()],
                                    style: AppTextStyles.caption,
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: AppColors.divider,
                            strokeWidth: 0.5,
                          ),
                        ),
                        barGroups: [
                          _makeGroup(0, 12, 5),
                          _makeGroup(1, 15, 6),
                          _makeGroup(2, 14, 7),
                          _makeGroup(3, 18, 5.5),
                          _makeGroup(4, 20, 6.2),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Tareas del día ────────────────────────
            const SectionHeader(title: 'Tareas del día'),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Column(
                children: [
                  ListRow(
                    iconBg: AppColors.danger.withOpacity(0.1),
                    icon: TablerIcons.alert_circle,
                    iconColor: AppColors.danger,
                    title: 'Vacunación lote norte',
                    subtitle: 'Ganadería · Vence hoy',
                    badgeText: 'URGENTE',
                    badgeColor: AppColors.danger,
                    onTap: () {},
                  ),
                  const Divider(height: 0, indent: 60),
                  ListRow(
                    iconBg: AppColors.sky5,
                    icon: TablerIcons.leaf,
                    iconColor: AppColors.sky,
                    title: 'Fertilización Lote A2',
                    subtitle: 'Palma · Para mañana',
                    badgeText: 'MEDIA',
                    badgeColor: AppColors.sky,
                    onTap: () {},
                  ),
                  const Divider(height: 0, indent: 60),
                  ListRow(
                    iconBg: AppColors.green4,
                    icon: TablerIcons.package,
                    iconColor: AppColors.fieldGreen,
                    title: 'Revisar inventario insumos',
                    subtitle: 'Administrativo · Sin fecha',
                    badgeText: 'BAJA',
                    badgeColor: AppColors.fieldGreen,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Alerta ────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.sky5,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.sky3, width: 1),
              ),
              child: Row(
                children: [
                  const Icon(TablerIcons.alarm, color: AppColors.sky, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Próxima cosecha de palma programada para el 20 de mayo',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'Ver',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.sky,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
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
          onTap: _onNavTap,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(TablerIcons.home),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(TablerIcons.pig),
              label: 'Ganado',
            ),
            BottomNavigationBarItem(
              icon: Icon(TablerIcons.plant_2),
              label: 'Palma',
            ),
            BottomNavigationBarItem(
              icon: Icon(TablerIcons.currency_dollar),
              label: 'Finanzas',
            ),
            BottomNavigationBarItem(
              icon: Icon(TablerIcons.list_check),
              label: 'Tareas',
            ),
          ],
        ),
      ),
    );
  }

  /// Genera un grupo de 2 barras (ingreso + gasto) para la gráfica
  BarChartGroupData _makeGroup(int x, double income, double expense) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: income,
          color: AppColors.sky,
          width: 8,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(3),
            topRight: Radius.circular(3),
          ),
        ),
        BarChartRodData(
          toY: expense,
          color: AppColors.warning,
          width: 8,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(3),
            topRight: Radius.circular(3),
          ),
        ),
      ],
    );
  }
}

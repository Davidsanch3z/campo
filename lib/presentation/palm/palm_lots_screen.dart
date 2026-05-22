import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/section_header.dart';

/// Pantalla de gestión de lotes de palma con KPIs y gráfica de producción
class PalmLotsScreen extends StatelessWidget {
  const PalmLotsScreen({super.key});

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
            Text('Palma de aceite', style: AppTextStyles.h3),
            Text('42 ha · 8 lotes', style: AppTextStyles.caption),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── KPI row ──────────────────────────────
            Row(
              children: const [
                Expanded(
                  child: KpiCard(
                    label: 'Producción abr.',
                    value: '38.6 t',
                    trend: '↑ 8% vs mar',
                    trendPositive: true,
                    accentColor: AppColors.fieldGreen,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: KpiCard(
                    label: 'Lotes activos',
                    value: '7 / 8',
                    trend: '1 renovación',
                    trendPositive: false,
                    accentColor: AppColors.sky,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Gráfica de producción ────────────────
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
                  Text('Producción ton TRF', style: AppTextStyles.h3),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: 55,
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
                                  '${value.toInt()}',
                                  style: AppTextStyles.caption.copyWith(fontSize: 9),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                const months = ['N', 'D', 'E', 'F', 'M', 'A'];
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
                          _makeBar(0, 28, 0.4),
                          _makeBar(1, 24, 0.5),
                          _makeBar(2, 34, 0.6),
                          _makeBar(3, 42, 0.7),
                          _makeBar(4, 38, 0.8),
                          _makeBar(5, 50, 1.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Lotes ────────────────────────────────
            const SectionHeader(title: 'Lotes'),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.85,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _LotCard(
                  lotNumber: 'LOTE-A01',
                  hectares: '5.2',
                  plants: 728,
                  lastHarvest: '8.4 ton',
                  isRenovation: false,
                ),
                _LotCard(
                  lotNumber: 'LOTE-A02',
                  hectares: '6.8',
                  plants: 952,
                  lastHarvest: '12.1 ton',
                  isRenovation: false,
                ),
                _LotCard(
                  lotNumber: 'LOTE-B01',
                  hectares: '4.5',
                  plants: 630,
                  lastHarvest: '6.2 ton',
                  isRenovation: false,
                ),
                _LotCard(
                  lotNumber: 'LOTE-B02',
                  hectares: '7.1',
                  plants: 994,
                  lastHarvest: '—',
                  isRenovation: true,
                ),
                _LotCard(
                  lotNumber: 'LOTE-C01',
                  hectares: '5.8',
                  plants: 812,
                  lastHarvest: '9.7 ton',
                  isRenovation: false,
                ),
                _LotCard(
                  lotNumber: 'LOTE-C02',
                  hectares: '4.2',
                  plants: 588,
                  lastHarvest: '5.8 ton',
                  isRenovation: false,
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _makeBar(int x, double value, double opacity) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: value,
          color: AppColors.fieldGreen.withOpacity(opacity),
          width: 14,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(3),
            topRight: Radius.circular(3),
          ),
        ),
      ],
    );
  }
}

/// Widget de tarjeta de lote de palma
class _LotCard extends StatelessWidget {
  final String lotNumber;
  final String hectares;
  final int plants;
  final String lastHarvest;
  final bool isRenovation;

  const _LotCard({
    required this.lotNumber,
    required this.hectares,
    required this.plants,
    required this.lastHarvest,
    required this.isRenovation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isRenovation
              ? const Color(0x4DE9A23B)
              : AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lotNumber,
            style: AppTextStyles.label.copyWith(
              color: isRenovation ? AppColors.warning : AppColors.sky,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(hectares, style: AppTextStyles.kpiValue),
          Text(
            'hectáreas',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                TablerIcons.plant,
                size: 12,
                color: AppColors.fieldGreen,
              ),
              const SizedBox(width: 4),
              Text(
                '$plants plantas',
                style: AppTextStyles.caption,
              ),
            ],
          ),
          const Spacer(),
          // Última cosecha
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            decoration: BoxDecoration(
              color: isRenovation
                  ? const Color(0xFFFFF7ED)
                  : AppColors.green4,
              borderRadius: BorderRadius.circular(8),
            ),
            child: isRenovation
                ? Text(
                    'Renovando',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF633806),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lastHarvest,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF27500A),
                        ),
                      ),
                      Text(
                        'última cosecha',
                        style: TextStyle(
                          fontSize: 9,
                          color: const Color(0xFF3B6D11),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

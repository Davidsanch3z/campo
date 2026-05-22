import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/widgets/section_header.dart';

/// Dashboard de finanzas con balance, ingresos/gastos y movimientos
class FinanceDashboardScreen extends StatelessWidget {
  const FinanceDashboardScreen({super.key});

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
            Text('Finanzas', style: AppTextStyles.h3),
            Text('Mayo 2026', style: AppTextStyles.caption),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Balance Card ─────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.sky4,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.sky3, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BALANCE DEL MES',
                    style: AppTextStyles.label,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '\$12.200.000',
                    style: AppTextStyles.kpiValue.copyWith(
                      fontSize: 26,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        TablerIcons.trending_up,
                        size: 12,
                        color: AppColors.fieldGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '↑ +\$1.4M vs abril',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.fieldGreen,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Sub-cards ingresos/gastos
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Ingresos', style: AppTextStyles.caption),
                              const SizedBox(height: 2),
                              Text(
                                '\$18.4M',
                                style: AppTextStyles.h3.copyWith(
                                  color: AppColors.fieldGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Gastos', style: AppTextStyles.caption),
                              const SizedBox(height: 2),
                              Text(
                                '\$6.2M',
                                style: AppTextStyles.h3.copyWith(
                                  color: AppColors.danger,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Movimientos ──────────────────────────
            const SectionHeader(title: 'Movimientos'),

            // Lista de transacciones
            _TransactionTile(
              type: 'ingreso',
              title: 'Venta palma — Extractora',
              category: 'Palma',
              date: '02 may',
              amount: '+\$8.2M',
            ),
            const SizedBox(height: 8),
            _TransactionTile(
              type: 'ingreso',
              title: 'Venta 3 novillos',
              category: 'Ganadería',
              date: '01 may',
              amount: '+\$4.8M',
            ),
            const SizedBox(height: 8),
            _TransactionTile(
              type: 'gasto',
              title: 'Medicamentos veterinarios',
              category: 'Insumos',
              date: '30 abr',
              amount: '-\$340K',
            ),
            const SizedBox(height: 8),
            _TransactionTile(
              type: 'gasto',
              title: 'Fertilizantes Lote A1',
              category: 'Insumos',
              date: '29 abr',
              amount: '-\$820K',
            ),
            const SizedBox(height: 8),
            _TransactionTile(
              type: 'gasto',
              title: 'Nómina abril',
              category: 'Personal',
              date: '28 abr',
              amount: '-\$3.1M',
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(TablerIcons.chart_bar),
      ),
    );
  }
}

/// Tile de transacción financiera
class _TransactionTile extends StatelessWidget {
  final String type;
  final String title;
  final String category;
  final String date;
  final String amount;

  const _TransactionTile({
    required this.type,
    required this.title,
    required this.category,
    required this.date,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = type == 'ingreso';
    final iconBg = isIncome ? AppColors.green4 : const Color(0xFFFEF0F0);
    final iconColor = isIncome ? AppColors.fieldGreen : AppColors.danger;
    final amountColor = isIncome ? AppColors.fieldGreen : AppColors.danger;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isIncome ? TablerIcons.arrow_up : TablerIcons.arrow_down,
              size: 16,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyBold),
                Text(
                  '$category · $date',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: AppTextStyles.bodyBold.copyWith(color: amountColor),
          ),
        ],
      ),
    );
  }
}

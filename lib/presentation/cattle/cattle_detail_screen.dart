import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/section_header.dart';

/// Pantalla de detalle de un animal con información completa
class CattleDetailScreen extends StatelessWidget {
  final String id;

  const CattleDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cloudWhite,
      appBar: AppBar(
        backgroundColor: AppColors.sky4,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(TablerIcons.arrow_left, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(id, style: AppTextStyles.h3),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(TablerIcons.edit, size: 20),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(TablerIcons.share, size: 20),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto/placeholder
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.sky5,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Center(
                child: Icon(
                  TablerIcons.photo,
                  size: 48,
                  color: AppColors.textHint,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Info principal
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _InfoRow(label: 'Código', value: id),
                  const Divider(height: 20, color: AppColors.divider),
                  _InfoRow(label: 'Raza', value: 'Brahman'),
                  const Divider(height: 20, color: AppColors.divider),
                  _InfoRow(label: 'Especie', value: 'Bovino'),
                  const Divider(height: 20, color: AppColors.divider),
                  _InfoRow(label: 'Sexo', value: 'Macho'),
                  const Divider(height: 20, color: AppColors.divider),
                  _InfoRow(label: 'Peso', value: '420 kg'),
                  const Divider(height: 20, color: AppColors.divider),
                  _InfoRow(label: 'Edad', value: '3 años'),
                  const Divider(height: 20, color: AppColors.divider),
                  _InfoRow(label: 'Lote', value: 'Lote Norte'),
                  const Divider(height: 20, color: AppColors.divider),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Estado', style: AppTextStyles.caption),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.fieldGreen.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'ACTIVO',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.fieldGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Historial médico
            const SectionHeader(title: 'Historial médico'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _HistoryItem(
                    icon: TablerIcons.vaccine,
                    title: 'Vacuna aftosa',
                    date: '15 abr 2026',
                    color: AppColors.fieldGreen,
                  ),
                  const Divider(height: 16, color: AppColors.divider),
                  _HistoryItem(
                    icon: TablerIcons.stethoscope,
                    title: 'Revisión veterinaria',
                    date: '02 mar 2026',
                    color: AppColors.sky,
                  ),
                  const Divider(height: 16, color: AppColors.divider),
                  _HistoryItem(
                    icon: TablerIcons.scale,
                    title: 'Pesaje — 415 kg',
                    date: '28 feb 2026',
                    color: AppColors.warning,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Notas
            const SectionHeader(title: 'Notas'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Animal en buen estado de salud. Responde bien a la suplementación alimentaria. Próxima revisión programada para junio.',
                style: AppTextStyles.body,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.caption),
        Text(value, style: AppTextStyles.bodyBold),
      ],
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String date;
  final Color color;
  const _HistoryItem({
    required this.icon,
    required this.title,
    required this.date,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title, style: AppTextStyles.bodyBold),
        ),
        Text(date, style: AppTextStyles.caption),
      ],
    );
  }
}

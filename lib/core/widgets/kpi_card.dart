import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Tarjeta de métrica KPI con borde superior de color
class KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String trend;
  final bool trendPositive;
  final Color accentColor;

  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.trend,
    required this.trendPositive,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Indicador de color superior
          Container(height: 3, color: accentColor),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.toUpperCase(), style: AppTextStyles.label),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.kpiValue),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                trendPositive
                    ? TablerIcons.trending_up
                    : TablerIcons.trending_down,
                size: 12,
                color: trendPositive ? AppColors.fieldGreen : AppColors.danger,
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  trend,
                  style: AppTextStyles.caption.copyWith(
                    color: trendPositive
                        ? AppColors.fieldGreen
                        : AppColors.warning,
                    fontSize: 10,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

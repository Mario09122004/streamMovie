import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class SeatLegendBar extends StatelessWidget {
  const SeatLegendBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.xs,
      children: [
        _LegendDot(color: AppColors.seatAvailable, borderColor: AppColors.seatAvailableBorder, label: 'Disponible'),
        _LegendDot(color: AppColors.seatSelected, borderColor: AppColors.primary, label: 'Seleccionado'),
        _LegendDot(color: AppColors.seatOccupied, borderColor: AppColors.seatOccupiedBorder, label: 'Ocupado'),
        _LegendDot(color: AppColors.seatVip, borderColor: AppColors.seatVipArmrest, label: 'VIP'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.borderColor, required this.label});

  final Color color;
  final Color borderColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(AppSpacing.xs),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}


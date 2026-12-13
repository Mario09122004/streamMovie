import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class BookingStepperHeader extends StatelessWidget {
  const BookingStepperHeader({
    super.key,
    required this.onBack,
    this.backLabel = 'Cambiar horario',
    this.currentStep = 1,
  });

  final VoidCallback onBack;
  final String backLabel;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton.icon(
            onPressed: onBack,
            style: TextButton.styleFrom(foregroundColor: AppColors.textPrimary),
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: Text(backLabel),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _stepPill(context, '1. Selección de asientos', active: currentStep == 1),
              const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.textMuted),
              _stepPill(context, '2. Dulcería', active: currentStep == 2),
              const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.textMuted),
              _stepPill(context, '3. Confirmación', active: currentStep == 3, style: theme.textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepPill(BuildContext context, String label, {required bool active, TextStyle? style}) {
    final color = active ? AppColors.primary : AppColors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: active ? AppColors.primary.withValues(alpha: 0.16) : AppColors.darkSurfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: active ? AppColors.primary : AppColors.border),
      ),
      child: Text(
        label,
        style: (style ?? Theme.of(context).textTheme.labelSmall)?.copyWith(
          color: active ? AppColors.textPrimary : color,
        ),
      ),
    );
  }
}


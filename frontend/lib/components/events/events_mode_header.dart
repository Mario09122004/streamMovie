import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class EventsModeHeader extends StatelessWidget {
  const EventsModeHeader({
    super.key,
    required this.showBranches,
    required this.selectedType,
    required this.onSelectBranches,
    required this.onSelectType,
  });

  final bool showBranches;
  final String? selectedType;
  final ValueChanged<bool> onSelectBranches;
  final ValueChanged<String?> onSelectType;

  static const _categories = {
    'festival': 'Festivales',
    'premiere': 'Preestrenos',
    'marathon': 'Maratones',
    'special': 'Especiales',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(showBranches ? 'Nuestras Sucursales' : 'Eventos Especiales', style: theme.textTheme.headlineMedium),
            _SegmentedModeToggle(showBranches: showBranches, onSelect: onSelectBranches),
          ],
        ),
        if (!showBranches) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilterChip(label: const Text('Todos'), selected: selectedType == null, onSelected: (_) => onSelectType(null)),
              ..._categories.entries.map(
                (e) => FilterChip(
                  label: Text(e.value),
                  selected: selectedType == e.key,
                  onSelected: (_) => onSelectType(selectedType == e.key ? null : e.key),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SegmentedModeToggle extends StatelessWidget {
  const _SegmentedModeToggle({required this.showBranches, required this.onSelect});

  final bool showBranches;
  final ValueChanged<bool> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceElevated,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _pill(context, 'Eventos Especiales', Icons.local_activity_outlined, !showBranches, () => onSelect(false)),
          _pill(context, 'Nuestras Sucursales', Icons.location_city_outlined, showBranches, () => onSelect(true)),
        ],
      ),
    );
  }

  Widget _pill(BuildContext context, String label, IconData icon, bool active, VoidCallback onTap) {
    final color = active ? AppColors.onPrimary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(color: active ? AppColors.primary : AppColors.scrimTransparent, borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: AppSpacing.xs),
            Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

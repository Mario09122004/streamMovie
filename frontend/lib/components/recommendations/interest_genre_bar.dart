import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/genre_model.dart';

class InterestGenreBar extends StatelessWidget {
  const InterestGenreBar({
    super.key,
    required this.genres,
    required this.selectedGenreIds,
    required this.isUpdating,
    required this.onToggleGenre,
  });

  final List<GenreModel> genres;
  final List<int> selectedGenreIds;
  final bool isUpdating;
  final ValueChanged<int> onToggleGenre;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (genres.isEmpty) return const SizedBox.shrink();
    final selected = selectedGenreIds.toSet();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded, size: 16, color: AppColors.accentWarm),
              const SizedBox(width: AppSpacing.xs),
              Text('Afina tus recomendaciones', style: theme.textTheme.titleMedium),
              const Spacer(),
              if (isUpdating)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: genres.map((g) {
              final isSelected = selected.contains(g.id);
              return FilterChip(
                label: Text(g.name),
                selected: isSelected,
                onSelected: isUpdating ? null : (_) => onToggleGenre(g.id),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}


import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/movie_model.dart';

class FavoriteMovieCompactCard extends StatelessWidget {
  const FavoriteMovieCompactCard({
    super.key,
    required this.movie,
    required this.onTap,
    required this.onRemove,
  });

  final MovieModel movie;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: SizedBox(
                  width: 46,
                  height: 64,
                  child: movie.posterUrl != null && movie.posterUrl!.isNotEmpty
                      ? Image.network(movie.posterUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _fallback())
                      : _fallback(),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(movie.title, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 13, color: AppColors.star),
                        const SizedBox(width: 3),
                        Text(movie.tmdbRating.toStringAsFixed(1), style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textPrimary)),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(movie.formattedDuration, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.favorite, color: AppColors.favorite, size: 18),
                tooltip: 'Quitar de favoritos',
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallback() => Container(
        color: AppColors.darkBackground,
        alignment: Alignment.center,
        child: const Icon(Icons.movie_outlined, size: 18, color: AppColors.textMuted),
      );
}


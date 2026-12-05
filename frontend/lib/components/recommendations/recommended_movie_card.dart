import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/movie_model.dart';

class RecommendedMovieCard extends StatelessWidget {
  const RecommendedMovieCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  final MovieModel movie;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = movie.effectiveMatchPercentage;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (movie.posterUrl != null && movie.posterUrl!.isNotEmpty)
                    Image.network(
                      movie.posterUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Center(child: Icon(Icons.movie_outlined)),
                    )
                  else
                    const Center(child: Icon(Icons.movie_outlined)),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppColors.scrimTransparent, AppColors.scrimDark],
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Text('$pct% Match', style: theme.textTheme.labelSmall?.copyWith(color: AppColors.onPrimary)),
                    ),
                  ),
                  if (onToggleFavorite != null)
                    Positioned(
                      top: AppSpacing.xs,
                      right: AppSpacing.xs,
                      child: GestureDetector(
                        onTap: onToggleFavorite,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: AppColors.scrimDark, shape: BoxShape.circle),
                          child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, size: 15, color: isFavorite ? AppColors.favorite : AppColors.textPrimary),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(movie.title, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(
                    movie.recommendationReason ?? 'Recomendada para ti',
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.accentWarm),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(movie.formattedDuration, style: theme.textTheme.bodySmall),
                      Text(
                        '★ ${movie.tmdbRating.toStringAsFixed(1)}',
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.star),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/movie_model.dart';

class UpcomingCountdownCard extends StatelessWidget {
  const UpcomingCountdownCard({
    super.key,
    required this.movie,
    required this.countdownLabel,
    required this.onTap,
    required this.onWatchTrailer,
    this.onRemind,
    this.isReminded = false,
  });

  final MovieModel movie;
  final String countdownLabel;
  final VoidCallback onTap;
  final VoidCallback onWatchTrailer;
  final VoidCallback? onRemind;
  final bool isReminded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Una fecha ya pasada es la del estreno original (reestreno).
    final dateLabel = movie.releaseDate.isBefore(DateTime.now()) ? 'Estreno original' : 'Estreno';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (movie.posterUrl != null)
                    Image.network(movie.posterUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => const Icon(Icons.movie))
                  else
                    const Icon(Icons.movie),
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
                    right: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.accentWarm,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Text(countdownLabel, style: theme.textTheme.labelSmall),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(movie.title, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('$dateLabel: ${formatDate(movie.releaseDate)} · ${movie.classification}', style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onWatchTrailer,
                          icon: const Icon(Icons.play_arrow_rounded, size: 16, color: AppColors.accentWarm),
                          label: const Text('Tráiler'),
                        ),
                      ),
                      if (onRemind != null) ...[
                        const SizedBox(width: AppSpacing.xs),
                        IconButton.outlined(
                          tooltip: isReminded ? 'Recordatorio activo' : 'Recordarme',
                          onPressed: onRemind,
                          style: isReminded
                              ? IconButton.styleFrom(
                                  side: const BorderSide(color: AppColors.secondary),
                                  foregroundColor: AppColors.secondary,
                                )
                              : null,
                          icon: Icon(
                            isReminded
                                ? Icons.notifications_active_rounded
                                : Icons.notifications_none_rounded,
                            size: 16,
                          ),
                        ),
                      ],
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

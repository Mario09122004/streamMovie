import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/movie_model.dart';
import '../common/max_width_container.dart';
import 'hero_backdrop_artwork.dart';

class HeroBannerSlide extends StatelessWidget {
  const HeroBannerSlide({
    super.key,
    required this.movie,
    required this.onReserve,
    required this.onWatchTrailer,
  });

  final MovieModel movie;
  final VoidCallback onReserve;
  final VoidCallback onWatchTrailer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width > 900;
    final isUpcoming = movie.isUpcoming;

    return Container(
      color: AppColors.darkBackground,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Stack(
            fit: StackFit.expand,
            children: [
              HeroBackdropArtwork(
                backdropUrl: movie.backdropUrl,
                posterUrl: movie.posterUrl,
                isWideDesktop: isWide,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: isWide ? const [0.0, 0.34, 0.56, 1.0] : const [0.0, 0.55, 1.0],
                    colors: isWide
                        ? const [AppColors.darkBackground, AppColors.darkBackground, AppColors.scrimMid, AppColors.scrimTransparent]
                        : const [AppColors.scrimDark, AppColors.scrimMid, AppColors.scrimTransparent],
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.55, 1.0],
                    colors: [AppColors.scrimTransparent, AppColors.darkBackground],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: MaxWidthContainer(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HeroStatusBadge(isUpcoming: isUpcoming, label: movie.heroBadgeLabel),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Chip(label: Text(movie.classification), visualDensity: VisualDensity.compact),
                            const SizedBox(width: AppSpacing.sm),
                            Text('${movie.formattedDuration} · ★ ${movie.tmdbRating.toStringAsFixed(1)}', style: theme.textTheme.bodyMedium),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(movie.title, style: theme.textTheme.displaySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: AppSpacing.sm),
                        Text(movie.synopsis, style: theme.textTheme.bodyMedium, maxLines: 3, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.sm,
                          children: [
                            ElevatedButton.icon(
                              onPressed: onReserve,
                              style: isUpcoming
                                  ? ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.accentWarm,
                                      foregroundColor: AppColors.onPrimary,
                                    )
                                  : null,
                              icon: Icon(
                                isUpcoming ? Icons.info_outline_rounded : Icons.confirmation_number_outlined,
                                size: 16,
                              ),
                              label: Text(isUpcoming ? 'Ver Estreno' : 'Reservar Ahora'),
                            ),
                            OutlinedButton.icon(
                              onPressed: onWatchTrailer,
                              icon: const Icon(Icons.play_arrow_rounded, size: 18, color: AppColors.accentWarm),
                              label: const Text('Ver Tráiler'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroStatusBadge extends StatelessWidget {
  const _HeroStatusBadge({required this.isUpcoming, required this.label});

  final bool isUpcoming;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = isUpcoming ? AppColors.secondary : AppColors.primary;
    final bg = isUpcoming
        ? AppColors.accentWarm.withValues(alpha: 0.22)
        : AppColors.primary.withValues(alpha: 0.22);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: accent.withValues(alpha: 0.8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUpcoming ? Icons.upcoming_rounded : Icons.local_movies_rounded,
            size: 14,
            color: isUpcoming ? AppColors.secondary : AppColors.textPrimary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isUpcoming ? AppColors.secondary : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

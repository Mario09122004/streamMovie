import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/movie_model.dart';

class TopMatchBanner extends StatelessWidget {
  const TopMatchBanner({
    super.key,
    required this.movie,
    required this.onOpenDetails,
    required this.onReserve,
  });

  final MovieModel movie;
  final VoidCallback onOpenDetails;
  final VoidCallback onReserve;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width > 760;
    final artUrl = movie.backdropUrl ?? movie.posterUrl;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.accentWarm.withValues(alpha: 0.45)),
      ),
      clipBehavior: Clip.antiAlias,
      child: isWide
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 340, child: _buildArtwork(artUrl)),
                  Expanded(child: _buildDetails(context)),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [AspectRatio(aspectRatio: 16 / 9, child: _buildArtwork(artUrl)), _buildDetails(context)],
            ),
    );
  }

  Widget _buildDetails(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildBadge(context, '${movie.effectiveMatchPercentage}% DE AFINIDAD · TU MATCH #1'),
          const SizedBox(height: AppSpacing.md),
          Text(movie.title, style: theme.textTheme.headlineMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.xs),
          Text(movie.recommendationReason ?? 'Recomendación destacada para ti', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.secondary)),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ...movie.genres.take(3).map((g) => Chip(label: Text(g.name), visualDensity: VisualDensity.compact)),
              Chip(label: Text('★ ${movie.tmdbRating.toStringAsFixed(1)} · ${movie.formattedDuration}'), visualDensity: VisualDensity.compact),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              ElevatedButton.icon(onPressed: onOpenDetails, icon: const Icon(Icons.play_circle_outline_rounded, size: 18), label: const Text('Ver Detalles y Tráiler')),
              if (!movie.isUpcoming)
                OutlinedButton.icon(onPressed: onReserve, icon: const Icon(Icons.confirmation_number_outlined, size: 17), label: const Text('Reservar')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildArtwork(String? url) {
    final fallback = Container(
      color: AppColors.darkSurfaceElevated,
      alignment: Alignment.center,
      child: const Icon(Icons.movie_outlined, size: 42, color: AppColors.textMuted),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        if (url != null && url.isNotEmpty) Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback) else fallback,
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [AppColors.scrimTransparent, AppColors.scrimMid]),
          ),
        ),
      ],
    );
  }

  Widget _buildBadge(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primary, AppColors.accentWarm]), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, size: 13, color: AppColors.onPrimary),
          const SizedBox(width: AppSpacing.xs),
          Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.onPrimary)),
        ],
      ),
    );
  }
}

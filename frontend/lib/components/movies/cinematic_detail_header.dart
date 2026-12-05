import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/movie_model.dart';
import '../common/max_width_container.dart';

class CinematicDetailHeader extends StatelessWidget {
  const CinematicDetailHeader({
    super.key,
    required this.movie,
    required this.onToggleFavorite,
    required this.isBusy,
  });

  final MovieModel movie;
  final VoidCallback onToggleFavorite;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.sizeOf(context).width > AppSpacing.desktopBreakpoint;

    return SizedBox(
      height: isDesktop ? 380 : 300,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _HeaderBackdrop(backdropUrl: movie.backdropUrl, posterUrl: movie.posterUrl),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.scrimMid, AppColors.scrimDark],
              ),
            ),
          ),
          Positioned(
            top: AppSpacing.md,
            left: AppSpacing.md,
            right: AppSpacing.md,
            child: MaxWidthContainer(
              padding: EdgeInsets.zero,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded, size: 17),
                    label: const Text('Volver'),
                  ),
                  IconButton.filledTonal(
                    onPressed: isBusy ? null : onToggleFavorite,
                    icon: Icon(movie.isFavorite ? Icons.favorite : Icons.favorite_border, color: movie.isFavorite ? AppColors.favorite : null),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: MaxWidthContainer(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    child: movie.posterUrl != null
                        ? Image.network(movie.posterUrl!, width: isDesktop ? 120 : 88, height: isDesktop ? 180 : 132, fit: BoxFit.cover)
                        : SizedBox(width: isDesktop ? 120 : 88, height: isDesktop ? 180 : 132, child: const Icon(Icons.movie)),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(movie.title, style: theme.textTheme.displaySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${movie.releaseYear} · ${movie.formattedDuration} · ${movie.classification} · ★ ${movie.tmdbRating.toStringAsFixed(1)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: movie.genres.map((g) => Chip(label: Text(g.name), visualDensity: VisualDensity.compact)).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderBackdrop extends StatelessWidget {
  const _HeaderBackdrop({this.backdropUrl, this.posterUrl});

  final String? backdropUrl;
  final String? posterUrl;

  @override
  Widget build(BuildContext context) {
    if (backdropUrl != null && backdropUrl!.isNotEmpty) {
      return Image.network(
        backdropUrl!,
        fit: BoxFit.cover,
        alignment: const Alignment(0.0, -0.25),
        errorBuilder: (_, _, _) => Container(color: AppColors.darkSurface),
      );
    }
    if (posterUrl != null && posterUrl!.isNotEmpty) {
      return ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Image.network(posterUrl!, fit: BoxFit.cover),
      );
    }
    return Container(color: AppColors.darkSurface);
  }
}

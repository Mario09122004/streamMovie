import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class HeroBackdropArtwork extends StatelessWidget {
  const HeroBackdropArtwork({
    super.key,
    this.backdropUrl,
    this.posterUrl,
    required this.isWideDesktop,
  });

  final String? backdropUrl;
  final String? posterUrl;
  final bool isWideDesktop;

  @override
  Widget build(BuildContext context) {
    final hasBackdrop = backdropUrl != null && backdropUrl!.isNotEmpty;
    final hasPoster = posterUrl != null && posterUrl!.isNotEmpty;

    if (!hasBackdrop && hasPoster) {
      return _VerticalPosterFallback(posterUrl: posterUrl!, isWideDesktop: isWideDesktop);
    }

    final artwork = hasBackdrop
        ? Image.network(
            backdropUrl!,
            fit: BoxFit.cover,
            alignment: const Alignment(0.0, -0.25),
            errorBuilder: (_, _, _) => Container(color: AppColors.darkSurface),
          )
        : Container(color: AppColors.darkSurface);

    if (!isWideDesktop) return artwork;

    return Align(
      alignment: Alignment.centerRight,
      child: FractionallySizedBox(
        widthFactor: 0.68,
        heightFactor: 1.0,
        child: artwork,
      ),
    );
  }
}

class _VerticalPosterFallback extends StatelessWidget {
  const _VerticalPosterFallback({
    required this.posterUrl,
    required this.isWideDesktop,
  });

  final String posterUrl;
  final bool isWideDesktop;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Image.network(posterUrl, fit: BoxFit.cover),
        ),
        Container(color: AppColors.scrimMid),
        Align(
          alignment: isWideDesktop ? const Alignment(0.65, 0.0) : Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: AspectRatio(
              aspectRatio: 2 / 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: Image.network(
                  posterUrl,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0.0, -0.25),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}


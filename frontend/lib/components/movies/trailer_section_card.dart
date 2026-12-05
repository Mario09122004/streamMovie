import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'trailer_backdrop_player.dart';

class TrailerSectionCard extends StatelessWidget {
  const TrailerSectionCard({
    super.key,
    required this.trailerUrl,
    this.backdropUrl,
    this.isModalOpen = false,
  });

  final String? trailerUrl;
  final String? backdropUrl;
  final bool isModalOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasTrailer = trailerUrl != null && trailerUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tráiler Oficial', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        if (!hasTrailer)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Tráiler oficial no disponible para este título.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          )
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  TrailerBackdropPlayer(
                    backdropUrl: backdropUrl,
                    trailerUrl: trailerUrl,
                    showVideo: kIsWeb,
                    isModalOpen: isModalOpen,
                  ),
                  if (!kIsWeb)
                    Container(
                      color: AppColors.scrimMid,
                      alignment: Alignment.center,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text(
                          'Reproducción embebida disponible en versión Web',
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class EventBannerHeader extends StatelessWidget {
  const EventBannerHeader({
    super.key,
    required this.imageUrl,
    required this.badgeLabel,
    required this.badgeColor,
    required this.priceLabel,
  });

  final String? imageUrl;
  final String badgeLabel;
  final Color badgeColor;
  final String priceLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (imageUrl != null && imageUrl!.isNotEmpty)
          Image.network(imageUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _fallback())
        else
          _fallback(),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.35, 1.0],
              colors: [AppColors.scrimTransparent, AppColors.scrimDark],
            ),
          ),
        ),
        Positioned(
          top: AppSpacing.sm,
          left: AppSpacing.sm,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(AppSpacing.radiusSm)),
            child: Text(badgeLabel, style: theme.textTheme.labelSmall?.copyWith(color: AppColors.onPrimary)),
          ),
        ),
        Positioned(
          top: AppSpacing.sm,
          right: AppSpacing.sm,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.scrimDark,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(priceLabel, style: theme.textTheme.labelSmall?.copyWith(color: AppColors.secondary)),
          ),
        ),
      ],
    );
  }

  Widget _fallback() => Container(
        color: AppColors.darkSurfaceElevated,
        alignment: Alignment.center,
        child: const Icon(Icons.movie_filter_outlined, size: 40, color: AppColors.textMuted),
      );
}

class EventMetaItem extends StatelessWidget {
  const EventMetaItem({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.accentWarm),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}


import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class CineHubLogo extends StatelessWidget {
  const CineHubLogo({
    super.key,
    this.large = false,
    this.showIcon = true,
  });

  final bool large;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wordStyle = large
        ? theme.textTheme.headlineMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          )
        : theme.textTheme.titleLarge?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          );
    final hubStyle = (large ? theme.textTheme.titleLarge : theme.textTheme.labelLarge)
        ?.copyWith(
      color: AppColors.onPrimary,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.6,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showIcon) ...[
          Icon(
            Icons.local_movies_rounded,
            size: large ? 28 : 22,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Text('Cine', style: wordStyle),
        const SizedBox(width: 3),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: large ? AppSpacing.sm + 2 : AppSpacing.sm,
            vertical: large ? 2 : 1,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Text('HUB', style: hubStyle),
        ),
      ],
    );
  }
}


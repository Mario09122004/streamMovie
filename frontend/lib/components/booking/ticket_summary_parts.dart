import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class TicketHeaderSection extends StatelessWidget {
  const TicketHeaderSection({
    super.key,
    required this.title,
    required this.cinemaLine,
    required this.dateTimeLine,
    this.posterUrl,
  });

  final String? posterUrl;
  final String title;
  final String cinemaLine;
  final String dateTimeLine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: SizedBox(
            width: 50,
            height: 72,
            child: posterUrl != null && posterUrl!.isNotEmpty
                ? Image.network(posterUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _fallback())
                : _fallback(),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: AppSpacing.xs),
              Text(cinemaLine, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 2),
              Text(dateTimeLine, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fallback() => Container(
        color: AppColors.darkSurfaceElevated,
        alignment: Alignment.center,
        child: const Icon(Icons.movie_outlined, color: AppColors.textMuted),
      );
}

class ViewQualityBadge extends StatelessWidget {
  const ViewQualityBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final accent = label.startsWith('Vista Óptima')
        ? AppColors.success
        : (label == 'Cerca de Pantalla' ? AppColors.accentWarm : AppColors.info);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: accent.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.visibility_outlined, size: 14, color: accent),
          const SizedBox(width: AppSpacing.xs),
          Flexible(child: Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: accent))),
        ],
      ),
    );
  }
}

class TicketPerforationDivider extends StatelessWidget {
  const TicketPerforationDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          _notch(const BorderRadius.horizontal(right: Radius.circular(10))),
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate((box.maxWidth / 8).floor(), (_) => Container(width: 4, height: 1, color: AppColors.border)),
              ),
            ),
          ),
          _notch(const BorderRadius.horizontal(left: Radius.circular(10))),
        ],
      ),
    );
  }

  Widget _notch(BorderRadius radius) => Container(
        width: 10,
        height: 20,
        decoration: BoxDecoration(
          color: AppColors.darkBackground,
          borderRadius: radius,
          border: Border.all(color: AppColors.border),
        ),
      );
}

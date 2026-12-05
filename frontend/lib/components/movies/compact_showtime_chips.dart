import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../models/showtime_model.dart';

class CompactShowtimeChips extends StatelessWidget {
  const CompactShowtimeChips({
    super.key,
    required this.showtimes,
    required this.onSelectShowtime,
  });

  final List<ShowtimeModel> showtimes;
  final ValueChanged<ShowtimeModel> onSelectShowtime;

  @override
  Widget build(BuildContext context) {
    if (showtimes.isEmpty) {
      return Text(
        'No hay funciones programadas por el momento.',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }

    return SizedBox(
      height: 74,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: showtimes.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, idx) => _ShowtimeMiniChip(
          showtime: showtimes[idx],
          onTap: () => onSelectShowtime(showtimes[idx]),
        ),
      ),
    );
  }
}

class _ShowtimeMiniChip extends StatefulWidget {
  const _ShowtimeMiniChip({required this.showtime, required this.onTap});

  final ShowtimeModel showtime;
  final VoidCallback onTap;

  @override
  State<_ShowtimeMiniChip> createState() => _ShowtimeMiniChipState();
}

class _ShowtimeMiniChipState extends State<_ShowtimeMiniChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final local = widget.showtime.startsAt.toLocal();
    final timeStr = '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    final cinema = widget.showtime.room?.cinema?.name ?? 'CineHUB';

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.darkSurfaceElevated : AppColors.darkSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: _hovered ? AppColors.primary : AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(timeStr, style: theme.textTheme.titleMedium),
                  const SizedBox(width: AppSpacing.sm),
                  Text('${widget.showtime.format} · ${widget.showtime.language}', style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '$cinema · \$${widget.showtime.price.toStringAsFixed(0)}',
                style: AppTypography.caption.copyWith(color: AppColors.accentWarm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


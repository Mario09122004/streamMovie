import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../models/showtime_model.dart';

class ShowtimeChipList extends StatelessWidget {
  const ShowtimeChipList({
    super.key,
    required this.showtime,
    required this.onTap,
  });

  final ShowtimeModel showtime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final local = showtime.startsAt.toLocal();
    final dateStr =
        '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
    final timeStr =
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    final cinemaName = showtime.room?.cinema?.name ?? 'CineHUB';
    final roomName = showtime.room?.name ?? 'Sala';

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppSpacing.md),
        title: Text(showtime.movieTitle ?? cinemaName, style: theme.textTheme.titleLarge),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Text(
            '$cinemaName · $roomName\n$dateStr · $timeStr · ${showtime.format} · ${showtime.language}',
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('\$${showtime.price.toStringAsFixed(0)}', style: AppTypography.price),
            Text('Asientos', style: theme.textTheme.bodySmall),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}


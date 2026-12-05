import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/cinema_model.dart';

class CinemaSelectorCard extends StatelessWidget {
  const CinemaSelectorCard({
    super.key,
    required this.cinema,
    required this.onViewShowtimes,
  });

  final CinemaModel cinema;
  final VoidCallback onViewShowtimes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on_outlined, color: AppColors.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(cinema.name, style: theme.textTheme.titleLarge)),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('${cinema.address}, ${cinema.city}', style: theme.textTheme.bodyMedium),
            if (cinema.phone != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text('Tel: ${cinema.phone}', style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: cinema.rooms
                  .map(
                    (room) => Chip(
                      label: Text('${room.name} (${room.roomType.toUpperCase()})'),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: onViewShowtimes,
                icon: const Icon(Icons.schedule),
                label: const Text('Ver horarios'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


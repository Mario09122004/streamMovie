import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/event_model.dart';
import 'event_banner_header.dart';

class EventBannerCard extends StatefulWidget {
  const EventBannerCard({
    super.key,
    required this.event,
    required this.isReminded,
    required this.onRemind,
    required this.onAcquirePass,
  });

  final EventModel event;
  final bool isReminded;
  final VoidCallback onRemind;
  final VoidCallback onAcquirePass;

  @override
  State<EventBannerCard> createState() => _EventBannerCardState();
}

class _EventBannerCardState extends State<EventBannerCard> {
  bool _hovered = false;

  Color _badgeColor(String type) => switch (type) {
        'festival' => AppColors.accentWarm,
        'premiere' => AppColors.primary,
        'marathon' => AppColors.info,
        _ => AppColors.secondary,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ev = widget.event;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: _hovered ? AppColors.primary.withValues(alpha: 0.7) : AppColors.border,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: EventBannerHeader(
                  imageUrl: ev.imageUrl,
                  badgeLabel: ev.categoryBadgeLabel,
                  badgeColor: _badgeColor(ev.eventType),
                  priceLabel: ev.formattedPrice,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ev.title, style: theme.textTheme.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: AppSpacing.xs),
                      Text(ev.description, style: theme.textTheme.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const Spacer(),
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.xs,
                        children: [
                          EventMetaItem(icon: Icons.calendar_today, label: ev.formattedDate),
                          EventMetaItem(icon: Icons.access_time, label: ev.formattedTime),
                          EventMetaItem(icon: Icons.location_on, label: ev.cinemaName ?? 'Todas las sucursales'),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildActionRow(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionRow() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: widget.onRemind,
            style: widget.isReminded
                ? OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.secondary), foregroundColor: AppColors.secondary)
                : null,
            icon: Icon(widget.isReminded ? Icons.notifications_active_rounded : Icons.notifications_none_rounded, size: 15),
            label: Text(widget.isReminded ? 'Recordatorio activo' : 'Recordarme', overflow: TextOverflow.ellipsis),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: widget.onAcquirePass,
            icon: const Icon(Icons.confirmation_number_outlined, size: 15),
            label: const Text('Adquirir Pase', overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
  }
}

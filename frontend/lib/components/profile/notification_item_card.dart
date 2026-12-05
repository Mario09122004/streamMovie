import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/reservation_model.dart';

class NotificationItemCard extends StatelessWidget {
  const NotificationItemCard({
    super.key,
    required this.notification,
    required this.onMarkAsRead,
    this.compact = false,
  });

  final NotificationModel notification;
  final VoidCallback onMarkAsRead;
  final bool compact;

  IconData _typeIcon(String type) => switch (type) {
        'reservation' => Icons.confirmation_number_outlined,
        'event' => Icons.event_outlined,
        'reminder' => Icons.notifications_active_outlined,
        'premiere' || 'release' => Icons.movie_creation_outlined,
        _ => Icons.campaign_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unread = !notification.isRead;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Container(
          decoration: BoxDecoration(
            color: unread ? AppColors.darkSurfaceElevated : AppColors.darkSurface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Stack(
            children: [
              if (unread)
                const Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  width: 3,
                  child: ColoredBox(color: AppColors.primary),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  unread ? AppSpacing.md + 3 : AppSpacing.md,
                  compact ? AppSpacing.sm + 2 : AppSpacing.md,
                  AppSpacing.md,
                  compact ? AppSpacing.sm + 2 : AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          _typeIcon(notification.type),
                          size: 16,
                          color: unread ? AppColors.primary : AppColors.textMuted,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        if (unread) ...[
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        Expanded(
                          child: Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                              color: unread ? AppColors.textPrimary : AppColors.textSecondary,
                            ),
                          ),
                        ),
                        if (!unread) ...[
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.darkBackground,
                              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              'Vista',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      notification.message,
                      maxLines: compact ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: unread ? AppColors.textSecondary : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Text(
                          notification.formattedDateLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        const Spacer(),
                        if (unread)
                          TextButton.icon(
                            onPressed: onMarkAsRead,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.success,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 2,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.done_all, size: 15),
                            label: const Text('Marcar vista'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


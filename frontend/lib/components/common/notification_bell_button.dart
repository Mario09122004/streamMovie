import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../controllers/notifications_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../profile/notification_item_card.dart';

class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({
    super.key,
    required this.controller,
    required this.onOpenProfile,
  });

  final NotificationsController controller;
  final VoidCallback onOpenProfile;

  Future<void> _openPopover(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierColor: AppColors.scrimMid,
      builder: (dialogCtx) => _NotificationsPopoverDialog(
        controller: controller,
        onOpenProfile: () {
          Navigator.of(dialogCtx).pop();
          onOpenProfile();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final unread = controller.unreadCount;
        final badgeText = unread > 9 ? '9+' : '$unread';
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, size: 20),
              tooltip: 'Notificaciones',
              onPressed: () => _openPopover(context),
            ),
            if (unread > 0)
              Positioned(
                top: 6,
                right: 6,
                child: IgnorePointer(
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      badgeText,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NotificationsPopoverDialog extends StatelessWidget {
  const _NotificationsPopoverDialog({
    required this.controller,
    required this.onOpenProfile,
  });

  final NotificationsController controller;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: const EdgeInsets.only(
          top: 60,
          right: AppSpacing.lg,
          left: AppSpacing.lg,
        ),
        child: PointerInterceptor(
          child: Material(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380, maxHeight: 470),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.scrimDark,
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) {
                    final recent = controller.notifications.take(8).toList();
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.md,
                            AppSpacing.sm,
                            AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.notifications_active_outlined,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  'Notificaciones (${controller.unreadCount})',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              if (controller.unreadCount > 0)
                                TextButton(
                                  onPressed: controller.markAllAsRead,
                                  child: const Text('Marcar todas como vistas'),
                                ),
                            ],
                          ),
                        ),
                        const Divider(height: 1, color: AppColors.border),
                        if (recent.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Text(
                              'No tienes notificaciones por ahora.',
                              style: theme.textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          )
                        else
                          Flexible(
                            child: ListView.builder(
                              shrinkWrap: true,
                              padding: const EdgeInsets.all(AppSpacing.md),
                              itemCount: recent.length,
                              itemBuilder: (_, idx) {
                                final item = recent[idx];
                                return NotificationItemCard(
                                  notification: item,
                                  compact: true,
                                  onMarkAsRead: () => controller.markAsRead(item.id),
                                );
                              },
                            ),
                          ),
                        const Divider(height: 1, color: AppColors.border),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: onOpenProfile,
                              icon: const Icon(Icons.open_in_new_rounded, size: 15),
                              label: const Text('Ver todas en Mi Perfil'),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


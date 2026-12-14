import 'package:flutter/material.dart';

import '../../controllers/notifications_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_model.dart';
import 'cinehub_logo.dart';
import 'max_width_container.dart';
import 'notification_bell_button.dart';
import 'top_bar_nav_link.dart';

class CinemaTopBar extends StatelessWidget {
  const CinemaTopBar({
    super.key,
    this.currentIndex,
    required this.onSelectIndex,
    required this.onSearchTap,
    required this.onLogoutTap,
    required this.user,
    required this.notificationsController,
  });

  final int? currentIndex;
  final ValueChanged<int> onSelectIndex;
  final VoidCallback onSearchTap;
  final VoidCallback onLogoutTap;
  final UserModel? user;
  final NotificationsController notificationsController;

  static const _navItems = [
    (0, 'Cartelera'),
    (1, 'Estrenos'),
    (2, 'Eventos'),
    (3, 'Recomendaciones'),
    (4, 'Dulcería'),
    (5, 'Mi Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAdmin = user?.isAdmin ?? false;
    final initial = (user?.displayName ?? 'U')[0].toUpperCase();

    return Container(
      height: 56,
      decoration: const BoxDecoration(
        color: AppColors.headerBackground,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: MaxWidthContainer(
        child: Row(
          children: [
            InkWell(
              onTap: () => onSelectIndex(0),
              child: const CineHubLogo(),
            ),
            const SizedBox(width: AppSpacing.xl),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _navItems
                      .map((e) => TopBarNavLink(
                            label: e.$2,
                            isActive: currentIndex == e.$1,
                            onTap: () => onSelectIndex(e.$1),
                          ))
                      .toList(),
                ),
              ),
            ),
            IconButton(icon: const Icon(Icons.search, size: 20), onPressed: onSearchTap),
            NotificationBellButton(
              controller: notificationsController,
              onOpenProfile: () => onSelectIndex(4),
            ),
            if (isAdmin)
              TextButton.icon(
                onPressed: () => onSelectIndex(6),
                style: currentIndex == 6
                    ? TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                      )
                    : null,
                icon: const Icon(Icons.admin_panel_settings_outlined, size: 16),
                label: const Text('Admin'),
              ),
            const SizedBox(width: AppSpacing.xs),
            InkWell(
              onTap: () => onSelectIndex(4),
              borderRadius: BorderRadius.circular(20),
              child: CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.primary,
                child: Text(initial, style: theme.textTheme.labelSmall),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton(
              icon: const Icon(Icons.logout_rounded, size: 19),
              tooltip: 'Cerrar sesión',
              onPressed: onLogoutTap,
            ),
          ],
        ),
      ),
    );
  }
}

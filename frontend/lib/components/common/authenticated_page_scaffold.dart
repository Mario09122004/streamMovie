import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'cinehub_logo.dart';
import 'cinema_top_bar.dart';
import 'logout_confirmation_dialog.dart';
import 'notification_bell_button.dart';

class AuthenticatedPageScaffold extends StatelessWidget {
  const AuthenticatedPageScaffold({
    super.key,
    required this.body,
    this.activeTab,
    this.mobileTitle,
    this.bottomNavigationBar,
  });

  final Widget body;
  final int? activeTab;
  final String? mobileTitle;
  final Widget? bottomNavigationBar;

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await LogoutConfirmationDialog.show(context);
    if (!confirmed || !context.mounted) return;
    await AppScope.of(context).authController.logout();
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final auth = deps.authController;
    final isDesktop = MediaQuery.sizeOf(context).width > AppSpacing.topBarBreakpoint;

    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) => Scaffold(
        appBar: isDesktop
            ? null
            : AppBar(
                title: mobileTitle != null ? Text(mobileTitle!) : const CineHubLogo(),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.search, size: 20),
                    tooltip: 'Buscar',
                    onPressed: () => deps.navigateToSection(context, 0, focusSearch: true),
                  ),
                  NotificationBellButton(
                    controller: deps.notificationsController,
                    onOpenProfile: () => deps.navigateToSection(context, 4),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout_rounded, size: 20),
                    tooltip: 'Cerrar sesión',
                    onPressed: () => _handleLogout(context),
                  ),
                ],
              ),
        drawer: isDesktop
            ? null
            : _MobileNavigationDrawer(
                userEmail: auth.user?.email ?? '',
                isAdmin: auth.isAdmin,
                activeTab: activeTab,
                onSelectIndex: (idx) {
                  Navigator.of(context).pop();
                  deps.navigateToSection(context, idx);
                },
                onLogout: () {
                  Navigator.of(context).pop();
                  _handleLogout(context);
                },
              ),
        body: Column(
          children: [
            if (isDesktop)
              CinemaTopBar(
                currentIndex: activeTab,
                onSelectIndex: (idx) => deps.navigateToSection(context, idx),
                onSearchTap: () => deps.navigateToSection(context, 0, focusSearch: true),
                onLogoutTap: () => _handleLogout(context),
                user: auth.user,
                notificationsController: deps.notificationsController,
              ),
            Expanded(child: body),
          ],
        ),
        bottomNavigationBar: isDesktop ? null : bottomNavigationBar,
      ),
    );
  }
}

class _MobileNavigationDrawer extends StatelessWidget {
  const _MobileNavigationDrawer({
    required this.userEmail,
    required this.isAdmin,
    required this.activeTab,
    required this.onSelectIndex,
    required this.onLogout,
  });

  final String userEmail;
  final bool isAdmin;
  final int? activeTab;
  final ValueChanged<int> onSelectIndex;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PointerInterceptor(
      child: Drawer(
        backgroundColor: AppColors.darkSurface,
        child: SafeArea(
          child: Column(
            children: [
              ListTile(
                title: const Align(
                  alignment: Alignment.centerLeft,
                  child: CineHubLogo(),
                ),
                subtitle: Text(userEmail, style: theme.textTheme.bodySmall),
              ),
              const Divider(color: AppColors.border),
              _item(0, Icons.local_movies_outlined, 'Cartelera'),
              _item(1, Icons.upcoming_outlined, 'Estrenos'),
              _item(2, Icons.event_outlined, 'Eventos'),
              _item(3, Icons.auto_awesome_outlined, 'Recomendaciones'),
              _item(4, Icons.fastfood_outlined, 'Dulcería'),
              _item(5, Icons.person_outline, 'Mi Perfil'),
              if (isAdmin) _item(6, Icons.admin_panel_settings_outlined, 'Admin'),
              const Spacer(),
              const Divider(color: AppColors.border),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppColors.primary),
                title: const Text('Cerrar sesión'),
                onTap: onLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int index, IconData icon, String title) {
    final selected = activeTab == index;
    return ListTile(
      selected: selected,
      selectedColor: AppColors.primary,
      leading: Icon(icon),
      title: Text(title),
      onTap: () => onSelectIndex(index),
    );
  }
}


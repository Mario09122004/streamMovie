import 'package:flutter/material.dart';

import '../../components/common/authenticated_page_scaffold.dart';
import '../../controllers/notifications_controller.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../admin/admin_view.dart';
import '../events/events_view.dart';
import '../movies/upcoming_view.dart';
import '../plus/plus_screen.dart';
import '../profile/profile_view.dart';
import '../snacks/snack_shop_view.dart';
import 'home_view.dart';

class MainShellView extends StatefulWidget {
  const MainShellView({super.key});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  bool _loaded = false;
  NotificationsController? _notifications;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final deps = AppScope.of(context);
    if (_notifications != deps.notificationsController) {
      _notifications?.removeListener(_onNotificationsChanged);
      _notifications = deps.notificationsController;
      _notifications!.addListener(_onNotificationsChanged);
    }
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        deps.moviesController.loadInitialCatalog();
        deps.favoritesController.loadFavorites();
        deps.notificationsController.loadNotifications();
      });
    }
  }

  void _onNotificationsChanged() {
    if (!mounted) return;
    final incoming = _notifications?.consumePendingAlert();
    if (incoming == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.darkSurfaceElevated,
        behavior: SnackBarBehavior.floating,
        content: Row(
          children: [
            const Icon(Icons.notifications_active, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text('${incoming.title}: ${incoming.message}'),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'Ver',
          textColor: AppColors.primary,
          onPressed: () => AppScope.of(context).navigateToSection(context, 4),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _notifications?.removeListener(_onNotificationsChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final auth = deps.authController;
    final nav = deps.navigationController;

    return ListenableBuilder(
      listenable: Listenable.merge([auth, nav]),
      builder: (context, _) {
        final isAdmin = auth.isAdmin;
        final pages = <Widget>[
          HomeView(searchFocusNode: nav.searchFocusNode),
          const UpcomingView(),
          const EventsView(),
          const PlusScreen(),
          const SnackShopView(),
          const ProfileView(),
          if (isAdmin) const AdminView(),
        ];

        final safeIndex = nav.currentTabIndex >= pages.length ? 0 : nav.currentTabIndex;
        return AuthenticatedPageScaffold(
          activeTab: safeIndex,
          body: IndexedStack(index: safeIndex, children: pages),
          bottomNavigationBar: NavigationBar(
            height: 58,
            selectedIndex: safeIndex,
            onDestinationSelected: (i) => deps.navigateToSection(context, i),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.local_movies_outlined), label: 'Cartelera'),
              const NavigationDestination(icon: Icon(Icons.upcoming_outlined), label: 'Estrenos'),
              const NavigationDestination(icon: Icon(Icons.event_outlined), label: 'Eventos'),
              const NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: 'Para ti'),
              const NavigationDestination(icon: Icon(Icons.fastfood_outlined), label: 'Dulcería'),
              const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Perfil'),
              if (isAdmin)
                const NavigationDestination(icon: Icon(Icons.admin_panel_settings_outlined), label: 'Admin'),
            ],
          ),
        );
      },
    );
  }
}

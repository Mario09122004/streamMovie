import 'package:flutter/material.dart';

import '../../components/common/edit_profile_dialog.dart';
import '../../components/common/empty_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/common/logout_confirmation_dialog.dart';
import '../../components/common/max_width_container.dart';
import '../../components/profile/favorite_movie_compact_card.dart';
import '../../components/profile/notification_item_card.dart';
import '../../controllers/favorites_controller.dart';
import '../../controllers/notifications_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../movies/movie_detail_view.dart';
import '../memberships/my_membership_view.dart';
import '../plans/my_plans_view.dart';
import '../plans/plan_view.dart';
import '../reservations/my_reservations_view.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final deps = AppScope.of(context);
        deps.profileController.loadProfileData();
        deps.notificationsController.loadNotifications();
        deps.favoritesController.loadFavorites();
      });
    }
  }

  Future<void> _editProfile() async {
    final deps = AppScope.of(context);
    final user = deps.authController.user;
    if (user == null) return;
    final res = await showEditProfileDialog(
      context,
      user: user,
      availableGenres: deps.moviesController.genres,
    );
    if (res != null) {
      final ok = await deps.authController.updateProfile(
        fullName: res.fullName,
        phone: res.phone,
        preferredGenres: res.genres,
      );
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(deps.authController.errorMessage ?? 'No se pudo guardar.')),
        );
      }
    }
  }

  Future<void> _openPlan() async {
    var code = '';
    final entered = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Código del plan'),
        content: TextField(
          autofocus: true,
          maxLength: 8,
          textCapitalization: TextCapitalization.characters,
          onChanged: (value) => code = value,
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.of(context).pop(code), child: const Text('Abrir')),
        ],
      ),
    );
    final clean = entered?.trim() ?? '';
    if (clean.isEmpty || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PlanView(code: clean)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final auth = deps.authController;
    final profile = deps.profileController;
    final notifications = deps.notificationsController;
    final favorites = deps.favoritesController;
    final isWide = MediaQuery.sizeOf(context).width > 760;

    return ListenableBuilder(
      listenable: Listenable.merge([auth, profile, notifications, favorites]),
      builder: (context, _) => RefreshIndicator(
        onRefresh: () => Future.wait([
          profile.loadProfileData(),
          notifications.loadNotifications(),
          favorites.loadFavorites(),
        ]),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          children: [
            MaxWidthContainer(
              maxWidth: AppSpacing.maxNarrowWidth,
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildAccountColumn(context, auth)),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          flex: 3,
                          child: _buildActivityColumn(context, profile, notifications, favorites),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAccountColumn(context, auth),
                        const SizedBox(height: AppSpacing.lg),
                        _buildActivityColumn(context, profile, notifications, favorites),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountColumn(BuildContext context, dynamic auth) {
    final theme = Theme.of(context);
    final user = auth.user;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Mi Perfil', style: theme.textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primary,
                      child: Text((user?.displayName ?? 'U')[0].toUpperCase(), style: theme.textTheme.titleLarge),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.displayName ?? '', style: theme.textTheme.titleLarge),
                          Text(user?.email ?? '', style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    Chip(label: Text(user?.roleDisplayLabel ?? 'Usuario CineHUB')),
                    if (user?.phone != null && user!.phone!.isNotEmpty) Chip(label: Text(user.phone!)),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _editProfile,
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Editar'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await LogoutConfirmationDialog.show(context);
                          if (ok && context.mounted) await auth.logout();
                        },
                        icon: const Icon(Icons.logout, size: 16, color: AppColors.primary),
                        label: const Text('Salir'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: ListTile(
            leading: const Icon(Icons.confirmation_number_outlined, color: AppColors.accentWarm),
            title: const Text('Mis Boletos y Reservaciones'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MyReservationsView()),
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.how_to_vote_outlined, color: AppColors.accentWarm),
            title: const Text('Mis planes'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MyPlansView()),
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.group_outlined, color: AppColors.accentWarm),
            title: const Text('Abrir plan con código'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openPlan,
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.card_membership, color: AppColors.primary),
            title: const Text('Mi membresía'),
            subtitle: const Text('Consulta y gestiona tu suscripción actual.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MyMembershipView()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityColumn(
    BuildContext context,
    ProfileController profile,
    NotificationsController notifications,
    FavoritesController favorites,
  ) {
    final theme = Theme.of(context);
    final favList = favorites.favoriteMovies;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mis Favoritos (${favList.length})', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.md),
                if (favorites.isLoading && favList.isEmpty)
                  const LoadingIndicator()
                else if (favList.isEmpty)
                  const EmptyStateBox(
                    title: 'Sin favoritos',
                    message: 'Marca películas con ♥ para verlas aquí al instante.',
                    icon: Icons.favorite_border,
                  )
                else
                  LayoutBuilder(
                    builder: (_, box) {
                      final cols = box.maxWidth > 520 ? 2 : 1;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisSpacing: AppSpacing.sm,
                          crossAxisSpacing: AppSpacing.sm,
                          mainAxisExtent: 82,
                        ),
                        itemCount: favList.length,
                        itemBuilder: (_, idx) {
                          final movie = favList[idx];
                          return FavoriteMovieCompactCard(
                            movie: movie,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => MovieDetailView(movieId: movie.id)),
                            ),
                            onRemove: () => favorites.toggleFavorite(movie),
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Notificaciones (${notifications.notifications.length})',
              style: theme.textTheme.titleLarge,
            ),
            if (notifications.unreadCount > 0)
              TextButton.icon(
                onPressed: notifications.markAllAsRead,
                icon: const Icon(Icons.done_all, size: 16),
                label: const Text('Marcar todas como vistas'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (notifications.notifications.isEmpty)
          const EmptyStateBox(
            title: 'Sin notificaciones',
            message: 'Activa recordatorios en Eventos o Estrenos para ver tus avisos aquí.',
          )
        else
          ...notifications.notifications.map(
            (n) => NotificationItemCard(
              notification: n,
              onMarkAsRead: () => notifications.markAsRead(n.id),
            ),
          ),
      ],
    );
  }
}

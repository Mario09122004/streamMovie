import 'package:flutter/material.dart';

import '../../components/common/empty_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/recommendations/interest_genre_bar.dart';
import '../../components/recommendations/recommended_movie_card.dart';
import '../../components/recommendations/top_match_banner.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/movie_model.dart';
import '../cinemas/showtimes_view.dart';
import '../movies/movie_detail_view.dart';
import '../reservations/my_reservations_view.dart';

class PlusScreen extends StatefulWidget {
  const PlusScreen({super.key});

  @override
  State<PlusScreen> createState() => _PlusScreenState();
}

class _PlusScreenState extends State<PlusScreen> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppScope.of(context).moviesController.fetchRecommendations();
      });
    }
  }

  Future<void> _onToggleGenre(int genreId) async {
    final deps = AppScope.of(context);
    final ok = await deps.authController.togglePreferredGenre(genreId);
    if (ok && mounted) {
      await deps.moviesController.fetchRecommendations();
    }
  }

  void _openDetail(MovieModel movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => MovieDetailView(movieId: movie.id)),
    );
  }

  void _openShowtimes(MovieModel movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ShowtimesView(movieId: movie.id, title: movie.title)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deps = AppScope.of(context);
    final movies = deps.moviesController;
    final auth = deps.authController;
    final favorites = deps.favoritesController;

    return ListenableBuilder(
      listenable: Listenable.merge([movies, auth, favorites]),
      builder: (context, _) => RefreshIndicator(
        onRefresh: movies.fetchRecommendations,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSpacing.maxBookingWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(theme),
                    const SizedBox(height: AppSpacing.md),
                    InterestGenreBar(
                      genres: movies.genres,
                      selectedGenreIds: auth.user?.preferredGenres ?? const [],
                      isUpdating: auth.isUpdatingPreferences,
                      onToggleGenre: _onToggleGenre,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (movies.isColdStartRecommendations) _buildColdStartNotice(theme),
                    _buildRecommendationsBody(theme, movies),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recomendados para ti', style: theme.textTheme.headlineMedium),
            Text('Motor inteligente de afinidad según tus gustos y reseñas', style: theme.textTheme.bodyMedium),
          ],
        ),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const MyReservationsView()),
          ),
          icon: const Icon(Icons.qr_code_2, size: 18),
          label: const Text('Mis Boletos'),
        ),
      ],
    );
  }

  Widget _buildColdStartNotice(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(Icons.favorite_border_rounded, size: 18, color: AppColors.favorite),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Aún no tienes favoritos. Marca películas con ♥ o elige tus géneros arriba para ver cambiar tu ranking.',
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsBody(ThemeData theme, dynamic movies) {
    if (movies.isRecommendationsLoading && movies.recommendations.isEmpty) {
      return const LoadingIndicator(message: 'Calculando afinidad...');
    }
    if (movies.recommendations.isEmpty) {
      return EmptyStateBox(
        title: 'Personaliza tus recomendaciones',
        message: 'Marca favoritos o elige tus géneros arriba.',
        icon: Icons.auto_awesome,
        actionLabel: 'Actualizar',
        onAction: movies.fetchRecommendations,
      );
    }

    final topMatch = movies.recommendations.first as MovieModel;
    final rest = (movies.recommendations as List<MovieModel>).skip(1).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TopMatchBanner(
          movie: topMatch,
          onOpenDetails: () => _openDetail(topMatch),
          onReserve: () => _openShowtimes(topMatch),
        ),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text('Selección Personalizada para Ti', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (_, constraints) {
              final cols = constraints.maxWidth > 900 ? 4 : 2;
              final cardWidth = (constraints.maxWidth - (cols - 1) * AppSpacing.md) / cols;
              final extent = (cardWidth * 1.32) + 108;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisExtent: extent,
                ),
                itemCount: rest.length,
                itemBuilder: (_, idx) {
                  final movie = rest[idx];
                  return RecommendedMovieCard(
                    movie: movie,
                    isFavorite: AppScope.of(context).favoritesController.isFavorite(movie.id),
                    onToggleFavorite: () => AppScope.of(context).favoritesController.toggleFavorite(movie),
                    onTap: () => _openDetail(movie),
                  );
                },
              );
            },
          ),
        ],
      ],
    );
  }
}

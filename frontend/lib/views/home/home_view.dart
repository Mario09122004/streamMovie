import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/common/empty_state_box.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/common/max_width_container.dart';
import '../../components/movies/genre_filter_bar.dart';
import '../../components/movies/hero_banner_carousel.dart';
import '../../components/movies/movie_poster_card.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../models/movie_model.dart';
import '../movies/movie_detail_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key, this.searchFocusNode});

  final FocusNode? searchFocusNode;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openDetail(MovieModel movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => MovieDetailView(movieId: movie.id)),
    );
  }

  Future<void> _openTrailer(MovieModel movie) async {
    final uri = Uri.tryParse(movie.trailerUrl ?? '');
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tráiler no disponible para esta película.')),
      );
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  int _gridColumns(double width) {
    if (width >= 1100) return 6;
    if (width >= 900) return 5;
    if (width >= 600) return 4;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deps = AppScope.of(context);
    final movies = deps.moviesController;
    final favorites = deps.favoritesController;
    final yearNow = DateTime.now().year;
    final years = <int?>[null, yearNow, yearNow - 1, yearNow - 2];

    return ListenableBuilder(
      listenable: Listenable.merge([movies, favorites]),
      builder: (context, _) {
        final heroMovies = movies.heroCarouselMovies;

        return RefreshIndicator(
          onRefresh: movies.loadInitialCatalog,
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              if (heroMovies.isNotEmpty && movies.searchQuery.isEmpty && movies.selectedGenreId == null)
                HeroBannerCarousel(
                  movies: heroMovies,
                  onReserve: _openDetail,
                  onWatchTrailer: _openTrailer,
                ),
              MaxWidthContainer(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            focusNode: widget.searchFocusNode,
                            onChanged: movies.onSearchChanged,
                            decoration: InputDecoration(
                              hintText: 'Buscar película por título...',
                              prefixIcon: const Icon(Icons.search, size: 18),
                              suffixIcon: _searchCtrl.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 18),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        movies.clearFilters();
                                      },
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<int?>(
                            value: movies.selectedYear,
                            items: years
                                .map((y) => DropdownMenuItem<int?>(value: y, child: Text(y == null ? 'Año: Todos' : '$y')))
                                .toList(),
                            onChanged: movies.selectYear,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (movies.genres.isNotEmpty)
                      GenreFilterBar(
                        genres: movies.genres,
                        selectedGenreId: movies.selectedGenreId,
                        onSelectGenre: movies.selectGenre,
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          movies.searchQuery.trim().isNotEmpty
                              ? 'Resultados de búsqueda'
                              : 'En Cartelera',
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          '${movies.nowPlaying.length} películas disponibles',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildContent(movies, favorites),
                    if (!movies.isFiltering && movies.upcoming.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xl),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            'Próximos Estrenos y Más Esperadas',
                            style: theme.textTheme.titleLarge,
                          ),
                          Text(
                            '${movies.upcoming.length} estrenos',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildPosterGrid(
                        items: movies.upcoming,
                        favorites: favorites,
                        isUpcomingSection: true,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(dynamic movies, dynamic favorites) {
    if (movies.isLoading && movies.nowPlaying.isEmpty) {
      return const LoadingIndicator(message: 'Cargando cartelera...');
    }
    if (movies.errorMessage != null && movies.nowPlaying.isEmpty) {
      return ErrorStateBox(message: movies.errorMessage!, onRetry: movies.loadInitialCatalog);
    }
    if (movies.nowPlaying.isEmpty) {
      return EmptyStateBox(
        title: 'Sin resultados',
        message: 'No encontramos películas con esos filtros.',
        actionLabel: 'Limpiar filtros',
        onAction: () {
          _searchCtrl.clear();
          movies.clearFilters();
        },
      );
    }
    return _buildPosterGrid(
      items: movies.nowPlaying as List<MovieModel>,
      favorites: favorites,
    );
  }

  Widget _buildPosterGrid({
    required List<MovieModel> items,
    required dynamic favorites,
    bool isUpcomingSection = false,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _gridColumns(constraints.maxWidth),
          mainAxisSpacing: AppSpacing.lg,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.56,
        ),
        itemCount: items.length,
        itemBuilder: (_, idx) {
          final movie = items[idx];
          return MoviePosterCard(
            movie: movie,
            isFavorite: favorites.isFavorite(movie.id) as bool,
            onToggleFavorite: () => favorites.toggleFavorite(movie),
            badgeOverride: isUpcomingSection ? movie.upcomingCountdownTag : null,
            onTap: () => _openDetail(movie),
          );
        },
      ),
    );
  }
}

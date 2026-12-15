import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:share_plus/share_plus.dart';

import '../../components/booking/date_selector_bar.dart';
import '../../components/common/authenticated_page_scaffold.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/common/max_width_container.dart';
import '../../components/movies/cinematic_detail_header.dart';
import '../../components/movies/compact_showtime_chips.dart';
import '../../components/movies/create_plan_dialog.dart';
import '../../components/movies/review_card.dart';
import '../../components/movies/trailer_section_card.dart';
import '../../components/movies/write_review_dialog.dart';
import '../../controllers/movie_detail_controller.dart';
import '../../core/app_scope.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/review_model.dart';
import '../../models/showtime_model.dart';
import '../plans/plan_view.dart';
import '../reservations/seat_selection_view.dart';

class MovieDetailView extends StatefulWidget {
  const MovieDetailView({super.key, required this.movieId});

  final int movieId;

  @override
  State<MovieDetailView> createState() => _MovieDetailViewState();
}

class _MovieDetailViewState extends State<MovieDetailView> {
  late MovieDetailController _ctrl;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _ctrl = AppScope.of(context).createMovieDetailController()..loadDetail(widget.movieId);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _openReviewDialog(String movieTitle, {ReviewModel? existing}) async {
    _ctrl.setModalOpen(true);
    var saved = false;
    try {
      saved = await WriteReviewDialog.show(
        context,
        movieId: widget.movieId,
        movieTitle: movieTitle,
        controller: _ctrl,
        existingReview: existing,
      );
    } finally {
      _ctrl.setModalOpen(false);
    }
    if (saved && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing != null
                ? '¡Reseña actualizada correctamente!'
                : '¡Reseña publicada correctamente!',
          ),
        ),
      );
    }
  }

  List<ShowtimeModel> _upcomingShowtimes(MovieDetailModel detail) =>
      detail.showtimes.where((st) => st.startsAt.isAfter(DateTime.now())).toList();

  Future<void> _createPlan(MovieDetailModel detail) async {
    final plans = AppScope.of(context).plansService;
    _ctrl.setModalOpen(true);
    final ids = await CreatePlanDialog.show(context, _upcomingShowtimes(detail));
    _ctrl.setModalOpen(false);
    if (ids == null || !mounted) return;
    try {
      final plan = await plans.create(ids);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PlanView(code: plan.code)),
      );
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _deleteReview(int reviewId) async {
    // Sin esto, el iframe del tráiler se queda con los clics del diálogo en web.
    _ctrl.setModalOpen(true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => PointerInterceptor(
        child: AlertDialog(
          title: const Text('¿Borrar tu reseña?'),
          content: const Text('No se puede deshacer.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
            TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Borrar')),
          ],
        ),
      ),
    );
    _ctrl.setModalOpen(false);
    if (confirmed != true || !mounted) return;
    final error = await _ctrl.deleteReview(reviewId);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _shareMovie(MovieDetailModel detail) async {
    final movie = detail.movie;
    final appUrl = Uri.base.replace(queryParameters: {'movie': movie.id.toString()}).toString();
    final text = '${movie.title}\n\n${movie.synopsis}\n\nConsulta la ficha en CineHUB: $appUrl';
    await Share.share(text, subject: 'CineHUB: ${movie.title}');
  }

  @override
  Widget build(BuildContext context) {
    final favorites = AppScope.of(context).favoritesController;
    return ListenableBuilder(
      listenable: Listenable.merge([_ctrl, favorites]),
      builder: (context, _) {
        if (_ctrl.isLoading) {
          return const AuthenticatedPageScaffold(
            activeTab: 0,
            mobileTitle: 'Cargando...',
            body: LoadingIndicator(message: 'Cargando película...'),
          );
        }
        if (_ctrl.errorMessage != null || _ctrl.detail == null) {
          return AuthenticatedPageScaffold(
            activeTab: 0,
            mobileTitle: 'Detalle',
            body: ErrorStateBox(message: _ctrl.errorMessage ?? 'No disponible', onRetry: () => _ctrl.loadDetail(widget.movieId)),
          );
        }
        final detail = _ctrl.detail!;
        final isFav = favorites.isFavorite(detail.movie.id);
        final isWide = MediaQuery.sizeOf(context).width > 800;

        return AuthenticatedPageScaffold(
          activeTab: 0,
          mobileTitle: detail.movie.title,
          body: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              CinematicDetailHeader(
                movie: detail.movie.copyWith(isFavorite: isFav),
                onToggleFavorite: () => favorites.toggleFavorite(detail.movie),
                isBusy: favorites.isPending(detail.movie.id),
              ),
              MaxWidthContainer(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: () => _shareMovie(detail),
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Compartir película'),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              MaxWidthContainer(
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: _buildMainInfo(context, detail)),
                          const SizedBox(width: AppSpacing.xl),
                          Expanded(flex: 2, child: _buildReviewsSection(context, detail)),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMainInfo(context, detail),
                          const SizedBox(height: AppSpacing.xl),
                          _buildReviewsSection(context, detail),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMainInfo(BuildContext context, MovieDetailModel detail) {
    final theme = Theme.of(context);
    final movie = detail.movie;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Funciones Disponibles', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        if (movie.status == 'upcoming')
          Text('Disponible próximamente en cartelera.', style: theme.textTheme.bodyMedium)
        else ...[
          DateSelectorBar(
            dates: _ctrl.availableDates,
            selectedDate: _ctrl.selectedDate,
            labelBuilder: _ctrl.formatDateLabel,
            onSelectDate: _ctrl.selectDate,
          ),
          const SizedBox(height: AppSpacing.md),
          CompactShowtimeChips(
            showtimes: _ctrl.filteredShowtimes,
            onSelectShowtime: (st) => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SeatSelectionView(showtimeId: st.id)),
            ),
          ),
          if (_upcomingShowtimes(detail).length >= 2) ...[
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: () => _createPlan(detail),
              icon: const Icon(Icons.group_add_outlined, size: 17),
              label: const Text('Armar plan con amigos'),
            ),
          ],
        ],
        const SizedBox(height: AppSpacing.lg),
        Text('Sinopsis', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(movie.synopsis, style: theme.textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.xl),
        TrailerSectionCard(
          trailerUrl: movie.trailerUrl,
          backdropUrl: movie.backdropUrl ?? movie.posterUrl,
          isModalOpen: _ctrl.isModalOpen,
        ),
      ],
    );
  }

  Widget _buildReviewsSection(BuildContext context, MovieDetailModel detail) {
    final theme = Theme.of(context);
    final avg = detail.movie.avgRating ?? 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text('Reseñas', style: theme.textTheme.titleLarge),
                const SizedBox(width: AppSpacing.sm),
                const Icon(Icons.star_rounded, size: 16, color: AppColors.star),
                const SizedBox(width: 2),
                Text(
                  '${avg.toStringAsFixed(1)} (${detail.reviews.length})',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            if (!_ctrl.hasCurrentUserReviewed)
              OutlinedButton(
                onPressed: () => _openReviewDialog(detail.movie.title),
                child: const Text('+ Escribir reseña'),
              )
            else
              Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
                    ),
                    child: Text(
                      '✓ Ya opinaste',
                      style: theme.textTheme.labelSmall?.copyWith(color: AppColors.success),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _openReviewDialog(
                      detail.movie.title,
                      existing: _ctrl.currentUserReview,
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text('Editar mi reseña'),
                  ),
                  TextButton.icon(
                    onPressed: () => _deleteReview(_ctrl.currentUserReview!.id),
                    icon: const Icon(Icons.delete_outline, size: 15),
                    label: const Text('Borrar'),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (detail.reviews.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text('Aún no hay reseñas. ¡Sé el primero en opinar!', style: theme.textTheme.bodyMedium),
            ),
          )
        else
          ...detail.reviews.map((r) => ReviewCard(review: r)),
      ],
    );
  }
}

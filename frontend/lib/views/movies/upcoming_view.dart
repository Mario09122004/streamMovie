import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../components/common/empty_state_box.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/common/max_width_container.dart';
import '../../components/movies/upcoming_countdown_card.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import 'movie_detail_view.dart';

class UpcomingView extends StatelessWidget {
  const UpcomingView({super.key});

  String _countdownText(DateTime releaseDate) {
    final diff = releaseDate.difference(DateTime.now());
    if (diff.isNegative) return 'Muy pronto';
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    return days == 0 ? 'Faltan ${hours}h' : 'Faltan ${days}d ${hours}h';
  }

  Future<void> _launchTrailer(BuildContext context, String? url) async {
    final uri = Uri.tryParse(url ?? '');
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tráiler aún no disponible.')),
      );
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _onRemindMovie(
    BuildContext context,
    int movieId,
    String title,
    DateTime releaseDate,
  ) async {
    final result = await AppScope.of(context).notificationsController.createReminder(
      title: 'Recordatorio activado',
      message: 'Te avisaremos antes del estreno de $title en CineHUB',
      relatedMovieId: movieId,
      scheduledFor: releaseDate,
      scheduledTitle: '¡Estreno disponible! $title',
      scheduledMessage: '$title ya alcanzó su fecha de estreno en CineHUB.',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.feedbackMessage)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deps = AppScope.of(context);
    final movies = deps.moviesController;
    final notifications = deps.notificationsController;

    return ListenableBuilder(
      listenable: Listenable.merge([movies, notifications]),
      builder: (context, _) {
        if (movies.isLoading && movies.upcoming.isEmpty) {
          return const LoadingIndicator(message: 'Cargando próximos estrenos...');
        }
        if (movies.errorMessage != null && movies.upcoming.isEmpty) {
          return ErrorStateBox(message: movies.errorMessage!, onRetry: movies.fetchUpcoming);
        }
        if (movies.upcoming.isEmpty) {
          return EmptyStateBox(
            title: 'Sin próximos estrenos',
            message: 'Vuelve pronto para nuevos lanzamientos.',
            actionLabel: 'Actualizar',
            onAction: movies.fetchUpcoming,
          );
        }

        return RefreshIndicator(
          onRefresh: movies.fetchUpcoming,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            children: [
              MaxWidthContainer(
                maxWidth: AppSpacing.maxNarrowWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Próximos Estrenos', style: theme.textTheme.headlineMedium),
                        IconButton(onPressed: movies.fetchUpcoming, icon: const Icon(Icons.refresh, size: 20)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    LayoutBuilder(
                      builder: (_, constraints) {
                        final cols = constraints.maxWidth > 720
                            ? 3
                            : constraints.maxWidth > 460
                                ? 2
                                : 1;
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            mainAxisSpacing: AppSpacing.md,
                            crossAxisSpacing: AppSpacing.md,
                            childAspectRatio: 0.62,
                          ),
                          itemCount: movies.upcoming.length,
                          itemBuilder: (_, idx) {
                            final movie = movies.upcoming[idx];
                            final reminded = notifications.hasReminderForMovie(movie.id);
                            return UpcomingCountdownCard(
                              movie: movie,
                              countdownLabel: _countdownText(movie.releaseDate),
                              isReminded: reminded,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(builder: (_) => MovieDetailView(movieId: movie.id)),
                              ),
                              onWatchTrailer: () => _launchTrailer(context, movie.trailerUrl),
                              onRemind: () => _onRemindMovie(
                                context,
                                movie.id,
                                movie.title,
                                movie.releaseDate,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

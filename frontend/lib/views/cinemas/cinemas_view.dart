import 'package:flutter/material.dart';

import '../../components/booking/cinema_selector_card.dart';
import '../../components/common/authenticated_page_scaffold.dart';
import '../../components/common/empty_state_box.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/common/max_width_container.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import 'showtimes_view.dart';

class CinemasView extends StatefulWidget {
  const CinemasView({super.key});

  @override
  State<CinemasView> createState() => _CinemasViewState();
}

class _CinemasViewState extends State<CinemasView> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AppScope.of(context).eventsController.loadCinemas();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = AppScope.of(context).eventsController;

    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) => AuthenticatedPageScaffold(
        activeTab: 2,
        mobileTitle: 'Sucursales y Salas',
        body: MaxWidthContainer(
          maxWidth: AppSpacing.maxNarrowWidth,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Builder(
            builder: (context) {
              if (ctrl.isLoading) return const LoadingIndicator(message: 'Cargando sucursales...');
              if (ctrl.errorMessage != null) return ErrorStateBox(message: ctrl.errorMessage!, onRetry: ctrl.loadCinemas);
              if (ctrl.cinemas.isEmpty) return const EmptyStateBox(title: 'Sin sucursales', message: 'No hay cines activos.');
              return ListView.separated(
                itemCount: ctrl.cinemas.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, idx) {
                  final cinema = ctrl.cinemas[idx];
                  return CinemaSelectorCard(
                    cinema: cinema,
                    onViewShowtimes: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => ShowtimesView(cinemaId: cinema.id, title: cinema.name)),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

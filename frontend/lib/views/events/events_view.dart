import 'package:flutter/material.dart';

import '../../components/common/empty_state_box.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/events/cinema_branch_card.dart';
import '../../components/events/event_banner_card.dart';
import '../../components/events/event_pass_dialog.dart';
import '../../components/events/events_mode_header.dart';
import '../../controllers/events_controller.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../models/event_model.dart';
import '../cinemas/showtimes_view.dart';

class EventsView extends StatefulWidget {
  const EventsView({super.key});

  @override
  State<EventsView> createState() => _EventsViewState();
}

class _EventsViewState extends State<EventsView> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppScope.of(context).eventsController.loadInitial();
      });
    }
  }

  Future<void> _onRemind(EventsController ctrl, EventModel event) async {
    final deps = AppScope.of(context);
    final venue = event.cinemaName ?? 'CineHUB';
    final result = await deps.notificationsController.createReminder(
      title: 'Recordatorio activado',
      message: 'Te avisaremos antes de ${event.title} en $venue',
      scheduledFor: event.eventDate,
      scheduledTitle: '¡Es hora! Empieza ${event.title}',
      scheduledMessage: 'Tu evento en $venue comienza ahora (${event.formattedTime}).',
    );
    if (!mounted) return;
    if (result.ok) {
      ctrl.markReminded(event.id);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.feedbackMessage)),
    );
  }

  Future<void> _onAcquirePass(EventsController ctrl, EventModel event) async {
    final passCode = ctrl.buildPassCode(event);
    final confirmed = await EventPassDialog.show(context, event: event, passCode: passCode);
    if (confirmed && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pase $passCode confirmado para "${event.title}".')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final ctrl = deps.eventsController;
    final notifications = deps.notificationsController;

    return ListenableBuilder(
      listenable: Listenable.merge([ctrl, notifications]),
      builder: (context, _) => RefreshIndicator(
        onRefresh: () => ctrl.showBranches
            ? ctrl.loadCinemas()
            : ctrl.loadEvents(type: ctrl.selectedType),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSpacing.maxBookingWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EventsModeHeader(
                      showBranches: ctrl.showBranches,
                      selectedType: ctrl.selectedType,
                      onSelectBranches: ctrl.setShowBranches,
                      onSelectType: (type) => ctrl.loadEvents(type: type),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ctrl.showBranches
                        ? _buildBranchesGrid(context, ctrl)
                        : _buildEventsGrid(context, ctrl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventsGrid(BuildContext context, EventsController ctrl) {
    if (ctrl.isLoading && ctrl.events.isEmpty) {
      return const LoadingIndicator(message: 'Cargando eventos...');
    }
    if (ctrl.errorMessage != null && ctrl.events.isEmpty) {
      return ErrorStateBox(
        message: ctrl.errorMessage!,
        onRetry: () => ctrl.loadEvents(type: ctrl.selectedType),
      );
    }
    if (ctrl.events.isEmpty) {
      return EmptyStateBox(
        title: 'Sin eventos',
        message: 'No hay eventos disponibles en esta categoría.',
        actionLabel: 'Ver todos',
        onAction: () => ctrl.loadEvents(),
      );
    }

    return LayoutBuilder(
      builder: (_, constraints) {
        final cols = constraints.maxWidth > 850 ? 2 : 1;
        final cardWidth = cols == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - AppSpacing.lg) / 2;
        final extent = (cardWidth * 9 / 16) + 195;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: AppSpacing.lg,
            crossAxisSpacing: AppSpacing.lg,
            mainAxisExtent: extent,
          ),
          itemCount: ctrl.events.length,
          itemBuilder: (_, idx) {
            final ev = ctrl.events[idx];
            return EventBannerCard(
              event: ev,
              isReminded: ctrl.isReminded(ev.id) ||
                  AppScope.of(context).notificationsController.hasReminderFor(ev.title),
              onRemind: () => _onRemind(ctrl, ev),
              onAcquirePass: () => _onAcquirePass(ctrl, ev),
            );
          },
        );
      },
    );
  }

  Widget _buildBranchesGrid(BuildContext context, EventsController ctrl) {
    if (ctrl.isLoading && ctrl.cinemas.isEmpty) {
      return const LoadingIndicator(message: 'Cargando sucursales...');
    }
    if (ctrl.errorMessage != null && ctrl.cinemas.isEmpty) {
      return ErrorStateBox(message: ctrl.errorMessage!, onRetry: ctrl.loadCinemas);
    }
    if (ctrl.cinemas.isEmpty) {
      return const EmptyStateBox(title: 'Sin sucursales', message: 'No hay cines activos.');
    }

    return LayoutBuilder(
      builder: (_, constraints) {
        final cols = constraints.maxWidth > 850 ? 2 : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: AppSpacing.lg,
            crossAxisSpacing: AppSpacing.lg,
            mainAxisExtent: 320,
          ),
          itemCount: ctrl.cinemas.length,
          itemBuilder: (_, idx) {
            final cinema = ctrl.cinemas[idx];
            return CinemaBranchCard(
              cinema: cinema,
              onExploreBillboard: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ShowtimesView(cinemaId: cinema.id, title: cinema.name),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

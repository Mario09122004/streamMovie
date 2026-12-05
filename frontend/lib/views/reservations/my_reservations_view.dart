import 'package:flutter/material.dart';

import '../../components/common/authenticated_page_scaffold.dart';
import '../../components/common/empty_state_box.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/reservations/digital_ticket_card.dart';
import '../../components/reservations/ticket_pass_dialogs.dart';
import '../../controllers/booking_controller.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/reservation_model.dart';

class MyReservationsView extends StatefulWidget {
  const MyReservationsView({super.key});

  @override
  State<MyReservationsView> createState() => _MyReservationsViewState();
}

class _MyReservationsViewState extends State<MyReservationsView> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppScope.of(context).bookingController.loadMyReservations();
      });
    }
  }

  Future<void> _handleCancel(BookingController booking, ReservationModel res) async {
    final confirmed = await CancelReservationDialog.show(context, res);
    if (!confirmed || !mounted) return;
    final err = await booking.cancelReservation(res.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err ?? 'Reservación ${res.reservationCode} cancelada.')),
      );
    }
  }

  void _exploreBillboard() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final booking = AppScope.of(context).bookingController;

    return ListenableBuilder(
      listenable: booking,
      builder: (context, _) => AuthenticatedPageScaffold(
        activeTab: 4,
        mobileTitle: 'Mis Boletos',
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSpacing.maxTicketsWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.md),
                  child: Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton.icon(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_back_rounded, size: 17),
                            label: const Text('Volver'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text('Mis Boletos', style: theme.textTheme.headlineMedium),
                        ],
                      ),
                      _FilterPillBar(
                        active: booking.reservationFilter,
                        onSelect: booking.setReservationFilter,
                      ),
                    ],
                  ),
                ),
                Expanded(child: _buildBody(booking)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BookingController booking) {
    if (booking.isLoading) return const LoadingIndicator(message: 'Cargando boletos...');
    if (booking.errorMessage != null) {
      return ErrorStateBox(message: booking.errorMessage!, onRetry: booking.loadMyReservations);
    }
    final items = booking.filteredReservations;
    if (booking.myReservations.isEmpty) {
      return Center(
        child: EmptyStateBox(
          title: 'Sin reservaciones',
          message: 'Aún no has reservado boletos en CineHUB.',
          icon: Icons.confirmation_number_outlined,
          actionLabel: 'Explorar Cartelera',
          onAction: _exploreBillboard,
        ),
      );
    }
    if (items.isEmpty) {
      return Center(
        child: EmptyStateBox(
          title: 'Sin coincidencias',
          message: 'No hay boletos con el filtro seleccionado.',
          icon: Icons.confirmation_number_outlined,
          actionLabel: 'Ver todos',
          onAction: () => booking.setReservationFilter(ReservationFilter.all),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: booking.loadMyReservations,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, idx) {
          final res = items[idx];
          return DigitalTicketCard(
            reservation: res,
            onEnlargePass: () => EnlargedPassDialog.show(context, res),
            onCancel: () => _handleCancel(booking, res),
          );
        },
      ),
    );
  }
}

class _FilterPillBar extends StatelessWidget {
  const _FilterPillBar({required this.active, required this.onSelect});

  final ReservationFilter active;
  final ValueChanged<ReservationFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceElevated,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _pill(context, 'Todos', ReservationFilter.all),
          _pill(context, 'Confirmados', ReservationFilter.confirmed),
          _pill(context, 'Cancelados', ReservationFilter.cancelled),
        ],
      ),
    );
  }

  Widget _pill(BuildContext context, String label, ReservationFilter value) {
    final selected = active == value;
    final color = selected ? AppColors.onPrimary : AppColors.textSecondary;
    return InkWell(
      onTap: () => onSelect(value),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.scrimTransparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color)),
      ),
    );
  }
}

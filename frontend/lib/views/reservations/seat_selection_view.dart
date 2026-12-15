import 'dart:ui';

import 'package:flutter/material.dart';

import '../../components/booking/best_seats_bar.dart';
import '../../components/booking/booking_stepper_header.dart';
import '../../components/booking/cinema_auditorium_3d.dart';
import '../../components/booking/cinema_curved_screen.dart';
import '../../components/booking/payment_dialog.dart';
import '../../components/booking/reservation_summary_card.dart';
import '../../components/booking/seat_legend_bar.dart';
import '../../components/booking/snack_menu.dart';
import '../../components/common/authenticated_page_scaffold.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/reservations/ticket_pass_dialogs.dart';
import '../../controllers/booking_controller.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/movie_model.dart';
import '../../models/showtime_model.dart';
import '../snacks/snack_step_view.dart';
import 'my_reservations_view.dart';

class SeatSelectionView extends StatefulWidget {
  const SeatSelectionView({super.key, required this.showtimeId});

  final int showtimeId;

  @override
  State<SeatSelectionView> createState() => _SeatSelectionViewState();
}

class _SeatSelectionViewState extends State<SeatSelectionView> {
  bool _loaded = false;
  bool _isConfirmed = false;
  bool _isBuying = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppScope.of(context).bookingController.loadSeatMap(widget.showtimeId);
      });
    }
  }

  MovieModel? _resolveMovie(int movieId) {
    final movies = AppScope.of(context).moviesController;
    final pool = [
      ...movies.nowPlaying,
      ...movies.upcoming,
      ...movies.featured,
      ...movies.recommendations,
    ];
    for (final movie in pool) {
      if (movie.id == movieId) return movie;
    }
    return null;
  }

  Future<void> _confirm() async {
    if (_isBuying) return; // Un doble toque no debe abrir dos compras.
    _isBuying = true;
    try {
      await _buy();
    } finally {
      _isBuying = false;
    }
  }

  Future<void> _buy() async {
    final booking = AppScope.of(context).bookingController;
    final snacks = await booking.loadSnacks();
    if (!mounted) return;
    // Si el catálogo no cargó, se salta el paso.
    final order = snacks.isEmpty
        ? <int, int>{}
        : await Navigator.of(context).push<Map<int, int>>(
            MaterialPageRoute(
              builder: (_) => SnackStepView(snacks: snacks, seatsTotal: booking.totalAmount),
            ),
          );
    if (order == null || !mounted) return;
    final couponController = TextEditingController();
    final couponCode = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cupón de promoción'),
        content: TextField(
          controller: couponController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(hintText: 'Opcional'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Omitir')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, couponController.text), child: const Text('Aplicar')),
        ],
      ),
    );
    final paid = await PaymentDialog.show(
      context,
      seatCodes: booking.selectedSeats.map((s) => s.seatCode).toList(),
      snackLines: snackLines(snacks, order),
      total: booking.totalAmount + snackTotal(snacks, order),
    );
    if (!paid || !mounted) return;
    final created = await booking.confirmBooking(widget.showtimeId, snacks: order, couponCode: couponCode);
    if (!mounted) return;
    if (created == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(booking.errorMessage ?? 'Error al reservar.')),
      );
      return;
    }
    setState(() => _isConfirmed = true);
    AppScope.of(context).notificationsController.loadNotifications();
    final action = await ReservationConfirmedDialog.show(context, created);
    if (!mounted) return;
    if (action == 'tickets') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const MyReservationsView()),
      );
    } else if (action == 'billboard') {
      AppScope.of(context).navigateToSection(context, 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = AppScope.of(context).bookingController;

    return ListenableBuilder(
      listenable: booking,
      builder: (context, _) {
        if (booking.isLoading) {
          return const AuthenticatedPageScaffold(
            activeTab: 0,
            mobileTitle: 'Asientos',
            body: LoadingIndicator(),
          );
        }
        if (booking.errorMessage != null && booking.activeShowtime == null) {
          return AuthenticatedPageScaffold(
            activeTab: 0,
            mobileTitle: 'Asientos',
            body: ErrorStateBox(message: booking.errorMessage!, onRetry: () => booking.loadSeatMap(widget.showtimeId)),
          );
        }
        final st = booking.activeShowtime;
        if (st == null) return const SizedBox.shrink();

        final movie = _resolveMovie(st.movieId);
        final backdropUrl = movie?.backdropUrl ?? movie?.posterUrl;

        return AuthenticatedPageScaffold(
          activeTab: 0,
          mobileTitle: st.movieTitle ?? 'Seleccionar Asientos',
          body: Stack(
            fit: StackFit.expand,
            children: [
              Container(color: AppColors.darkBackground),
              if (backdropUrl != null && backdropUrl.isNotEmpty)
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.07,
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                      child: Image.network(
                        backdropUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: AppSpacing.maxBookingWidth),
                    child: LayoutBuilder(
                      builder: (_, constraints) {
                        final isDesktop = constraints.maxWidth > 900;
                        final stage = _buildStage(st, booking, isDesktop);
                        final summary = ReservationSummaryCard(
                          showtime: st,
                          posterUrl: movie?.posterUrl,
                          selectedSeats: booking.selectedSeats,
                          viewQualityLabel: booking.getViewQualityLabel(),
                          unitPrice: booking.unitPrice,
                          totalAmount: booking.totalAmount,
                          isSubmitting: booking.isSubmitting,
                          onRemoveSeat: booking.toggleSeat,
                          onClearSeats: booking.clearSelection,
                          onConfirm: _confirm,
                        );

                        return SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              BookingStepperHeader(
                                currentStep: _isConfirmed ? 3 : 1,
                                onBack: () => Navigator.of(context).maybePop(),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              if (isDesktop)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(flex: 68, child: stage),
                                    const SizedBox(width: AppSpacing.xl),
                                    Expanded(flex: 32, child: summary),
                                  ],
                                )
                              else ...[
                                stage,
                                const SizedBox(height: AppSpacing.lg),
                                summary,
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStage(ShowtimeModel st, BookingController booking, bool isDesktop) {
    final isVipRoom = st.room?.roomType.toLowerCase() == 'vip';
    return Container(
      constraints: BoxConstraints(minHeight: isDesktop ? 560 : 0),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CinemaCurvedScreen(
            is3DView: booking.is3DView,
            onToggleViewMode: booking.toggleViewMode,
          ),
          const SizedBox(height: AppSpacing.md),
          BestSeatsBar(
            onPick: (count, accessible) {
              if (!booking.pickBestSeats(count, accessible: accessible)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No quedan asientos juntos con esas condiciones.')),
                );
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (_, box) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: box.maxWidth),
                child: Center(
                  child: CinemaAuditorium3D(
                    seats: st.seats,
                    columns: st.room?.seatsPerRow ?? 8,
                    price: booking.unitPrice,
                    is3DView: booking.is3DView,
                    isVipRoom: isVipRoom,
                    selectedSeatIds: booking.selectedSeatIds,
                    hoveredSeatId: booking.hoveredSeat?.id,
                    onToggleSeat: (seatId) {
                      if (!booking.toggleSeat(seatId)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Máximo ${BookingController.maxSeats} asientos por reserva.'),
                          ),
                        );
                      }
                    },
                    onHoverSeat: booking.setHoveredSeat,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SeatLegendBar(),
        ],
      ),
    );
  }
}

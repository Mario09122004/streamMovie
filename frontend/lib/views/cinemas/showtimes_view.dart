import 'package:flutter/material.dart';

import '../../components/booking/showtime_chip_list.dart';
import '../../components/common/authenticated_page_scaffold.dart';
import '../../components/common/empty_state_box.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/common/max_width_container.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../reservations/seat_selection_view.dart';

class ShowtimesView extends StatefulWidget {
  const ShowtimesView({super.key, this.movieId, this.cinemaId, this.title});

  final int? movieId;
  final int? cinemaId;
  final String? title;

  @override
  State<ShowtimesView> createState() => _ShowtimesViewState();
}

class _ShowtimesViewState extends State<ShowtimesView> {
  bool _loaded = false;
  late final List<DateTime> _dates;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dates = List.generate(4, (i) => now.add(Duration(days: i)));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AppScope.of(context).bookingController.loadShowtimes(
          movieId: widget.movieId,
          cinemaId: widget.cinemaId,
        );
      });
    }
  }

  String _dateParam(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final booking = AppScope.of(context).bookingController;

    return ListenableBuilder(
      listenable: booking,
      builder: (context, _) => AuthenticatedPageScaffold(
        activeTab: 2,
        mobileTitle: widget.title ?? 'Horarios',
        body: MaxWidthContainer(
          maxWidth: AppSpacing.maxNarrowWidth,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded, size: 17),
                    label: const Text('Volver'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(widget.title ?? 'Horarios', style: Theme.of(context).textTheme.titleLarge, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        label: const Text('Todas'),
                        selected: booking.selectedDate == null,
                        onSelected: (_) => booking.loadShowtimes(movieId: widget.movieId, cinemaId: widget.cinemaId),
                      ),
                    ),
                    ..._dates.map((d) {
                      final param = _dateParam(d);
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: FilterChip(
                          label: Text('${d.day}/${d.month}'),
                          selected: booking.selectedDate == param,
                          onSelected: (_) => booking.loadShowtimes(
                            movieId: widget.movieId,
                            cinemaId: widget.cinemaId,
                            date: booking.selectedDate == param ? null : param,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (booking.isLoading) return const LoadingIndicator(message: 'Buscando horarios...');
                    if (booking.errorMessage != null) {
                      return ErrorStateBox(
                        message: booking.errorMessage!,
                        onRetry: () => booking.loadShowtimes(movieId: widget.movieId, cinemaId: widget.cinemaId),
                      );
                    }
                    if (booking.showtimes.isEmpty) {
                      return const EmptyStateBox(title: 'Sin funciones', message: 'Prueba con otra fecha.');
                    }
                    return ListView.separated(
                      itemCount: booking.showtimes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (_, idx) {
                        final st = booking.showtimes[idx];
                        return ShowtimeChipList(
                          showtime: st,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => SeatSelectionView(showtimeId: st.id)),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

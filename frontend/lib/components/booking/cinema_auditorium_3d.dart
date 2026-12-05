import 'package:flutter/material.dart';

import '../../controllers/booking_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/seat_model.dart';
import 'cinema_3d_seat_widget.dart';

class CinemaAuditorium3D extends StatelessWidget {
  const CinemaAuditorium3D({
    super.key,
    required this.seats,
    required this.columns,
    required this.price,
    required this.is3DView,
    required this.isVipRoom,
    required this.selectedSeatIds,
    required this.hoveredSeatId,
    required this.onToggleSeat,
    required this.onHoverSeat,
  });

  final List<SeatModel> seats;
  final int columns;
  final double price;
  final bool is3DView;
  final bool isVipRoom;
  final Set<int> selectedSeatIds;
  final int? hoveredSeatId;
  final ValueChanged<int> onToggleSeat;
  final ValueChanged<SeatModel?> onHoverSeat;

  @override
  Widget build(BuildContext context) {
    final rows = _groupByRow(seats);
    final entries = rows.entries.toList();
    final splitIndex = (columns + 1) ~/ 2;
    final matrix = is3DView
        ? (Matrix4.identity()
          ..setEntry(3, 2, 0.0014)
          ..rotateX(-0.44))
        : Matrix4.identity();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      transformAlignment: Alignment.center,
      transform: matrix,
      padding: EdgeInsets.symmetric(
        vertical: is3DView ? AppSpacing.xl : AppSpacing.md,
        horizontal: AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(entries.length, (rowIndex) {
          final entry = entries[rowIndex];
          final left = entry.value.where((s) => BookingController.seatColumnNumber(s.seatCode) <= splitIndex).toList();
          final right = entry.value.where((s) => BookingController.seatColumnNumber(s.seatCode) > splitIndex).toList();
          final rowSpacing = is3DView ? AppSpacing.md + (rowIndex * 1.6) : AppSpacing.sm;
          return Padding(
            padding: EdgeInsets.only(bottom: rowSpacing),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _rowMarker(context, entry.key),
                const SizedBox(width: AppSpacing.md),
                ...left.map(_buildSeat),
                _centerAisle(),
                ...right.map(_buildSeat),
                const SizedBox(width: AppSpacing.md),
                _rowMarker(context, entry.key),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSeat(SeatModel seat) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3.5),
      child: Cinema3DSeatWidget(
        seat: seat,
        price: price,
        isSelected: selectedSeatIds.contains(seat.id),
        isHovered: hoveredSeatId == seat.id,
        isVipRoom: isVipRoom,
        onTap: () => onToggleSeat(seat.id),
        onHoverChanged: (hovering) => onHoverSeat(hovering ? seat : null),
      ),
    );
  }

  Widget _rowMarker(BuildContext context, String label) => SizedBox(
        width: 20,
        child: Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textMuted)),
      );

  Widget _centerAisle() => Container(
        width: 26,
        height: 44,
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [AppColors.scrimTransparent, AppColors.aisleGlow, AppColors.scrimTransparent]),
        ),
        child: Center(child: Container(width: 1, height: 28, color: AppColors.aisleLine)),
      );

  Map<String, List<SeatModel>> _groupByRow(List<SeatModel> all) {
    final grouped = <String, List<SeatModel>>{};
    for (final seat in all) {
      grouped.putIfAbsent(BookingController.seatRowLabel(seat.seatCode), () => []).add(seat);
    }
    final keys = grouped.keys.toList()..sort();
    return {
      for (final k in keys)
        k: grouped[k]!..sort((a, b) => BookingController.seatColumnNumber(a.seatCode).compareTo(BookingController.seatColumnNumber(b.seatCode))),
    };
  }
}

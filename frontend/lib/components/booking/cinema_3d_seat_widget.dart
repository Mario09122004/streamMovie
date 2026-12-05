import 'package:flutter/material.dart';

import '../../controllers/booking_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../models/seat_model.dart';

class Cinema3DSeatWidget extends StatelessWidget {
  const Cinema3DSeatWidget({
    super.key,
    required this.seat,
    required this.price,
    required this.isSelected,
    required this.isHovered,
    required this.isVipRoom,
    required this.onTap,
    required this.onHoverChanged,
  });

  final SeatModel seat;
  final double price;
  final bool isSelected;
  final bool isHovered;
  final bool isVipRoom;
  final VoidCallback? onTap;
  final ValueChanged<bool> onHoverChanged;

  @override
  Widget build(BuildContext context) {
    final occupied = seat.isOccupied;
    final isVip = isVipRoom || seat.seatType == 'vip';
    final row = BookingController.seatRowLabel(seat.seatCode);
    final col = BookingController.seatColumnNumber(seat.seatCode);
    final liftY = occupied ? 0.0 : (isSelected ? -5.0 : (isHovered ? -3.0 : 0.0));

    final bodyColor = occupied
        ? AppColors.seatOccupied
        : isSelected
            ? AppColors.seatSelected
            : (isHovered ? AppColors.darkSurfaceElevated : AppColors.seatAvailable);
    final borderColor = occupied
        ? AppColors.seatOccupiedBorder
        : isSelected
            ? AppColors.textPrimary
            : (isHovered ? AppColors.textSecondary : AppColors.seatAvailableBorder);
    final armColor = occupied
        ? AppColors.seatOccupiedBorder
        : isSelected
            ? AppColors.seatSelectedDark
            : (isVip ? AppColors.seatVipArmrest : AppColors.seatArmrest);

    final tooltipMsg = occupied
        ? 'Fila $row · Asiento $col — Ocupado'
        : 'Fila $row · Asiento $col — \$${price.toStringAsFixed(0)} MXN${isVip ? ' · VIP' : ''}';

    return Tooltip(
      message: tooltipMsg,
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.border),
      ),
      textStyle: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textPrimary),
      child: MouseRegion(
        cursor: occupied ? SystemMouseCursors.basic : SystemMouseCursors.click,
        onEnter: occupied ? null : (_) => onHoverChanged(true),
        onExit: occupied ? null : (_) => onHoverChanged(false),
        child: GestureDetector(
          onTap: occupied ? null : onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            width: 42,
            height: 44,
            transform: Matrix4.translationValues(0, liftY, 0),
            child: _buildArmchair(occupied, bodyColor, borderColor, armColor),
          ),
        ),
      ),
    );
  }

  Widget _buildArmchair(bool occupied, Color body, Color border, Color arm) {
    final textColor = occupied ? AppColors.seatOccupiedText : AppColors.textPrimary;
    final shadows = isSelected
        ? const [BoxShadow(color: AppColors.seatSelectedGlow, blurRadius: 14, spreadRadius: 1.5, offset: Offset(0, 4))]
        : (occupied ? const <BoxShadow>[] : const [BoxShadow(color: AppColors.scrimDark, blurRadius: 5, offset: Offset(0, 4))]);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: body,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(3)),
            border: Border.all(color: border, width: 1.1),
            boxShadow: shadows,
          ),
          child: Text(seat.seatCode, style: AppTypography.seatCode.copyWith(color: textColor)),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(width: 5, height: 15, decoration: BoxDecoration(color: arm, borderRadius: BorderRadius.circular(2.5))),
            const SizedBox(width: 2),
            Container(
              width: 28,
              height: 13,
              decoration: BoxDecoration(color: body, borderRadius: BorderRadius.circular(4), border: Border.all(color: border, width: 0.9)),
            ),
            const SizedBox(width: 2),
            Container(width: 5, height: 15, decoration: BoxDecoration(color: arm, borderRadius: BorderRadius.circular(2.5))),
          ],
        ),
      ],
    );
  }
}

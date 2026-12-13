import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../models/seat_model.dart';
import '../../models/showtime_model.dart';
import '../common/app_primary_button.dart';
import 'ticket_summary_parts.dart';

class ReservationSummaryCard extends StatelessWidget {
  const ReservationSummaryCard({
    super.key,
    required this.showtime,
    required this.selectedSeats,
    required this.viewQualityLabel,
    required this.unitPrice,
    required this.totalAmount,
    required this.isSubmitting,
    required this.onRemoveSeat,
    required this.onClearSeats,
    required this.onConfirm,
    this.posterUrl,
  });

  final ShowtimeModel showtime;
  final List<SeatModel> selectedSeats;
  final String viewQualityLabel;
  final double unitPrice;
  final double totalAmount;
  final bool isSubmitting;
  final ValueChanged<int> onRemoveSeat;
  final VoidCallback onClearSeats;
  final VoidCallback onConfirm;
  final String? posterUrl;

  String _formatDateTime(DateTime utc) {
    final dt = utc.toLocal();
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} · $hh:$mm hrs';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cinemaName = showtime.room?.cinema?.name ?? 'Cine';
    final roomName = showtime.room?.name ?? 'Sala';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: TicketHeaderSection(
              posterUrl: posterUrl,
              title: showtime.movieTitle ?? 'Función',
              cinemaLine: '$cinemaName · $roomName',
              dateTimeLine: '${_formatDateTime(showtime.startsAt)} · ${showtime.format} · ${showtime.language}',
            ),
          ),
          if (selectedSeats.isNotEmpty && viewQualityLabel.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
              child: ViewQualityBadge(label: viewQualityLabel),
            ),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Asientos seleccionados', style: theme.textTheme.titleMedium),
                    if (selectedSeats.isNotEmpty)
                      TextButton.icon(
                        onPressed: onClearSeats,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                        ),
                        icon: const Icon(Icons.clear_all_rounded, size: 15),
                        label: const Text('Limpiar'),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (selectedSeats.isEmpty)
                  Text('Elige tus butacas en el mapa de la sala.', style: theme.textTheme.bodyMedium)
                else
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: selectedSeats
                        .map(
                          (s) => InputChip(
                            label: Text(s.seatCode),
                            deleteIcon: const Icon(Icons.close, size: 14),
                            onDeleted: () => onRemoveSeat(s.id),
                            onPressed: () => onRemoveSeat(s.id),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ),
          const TicketPerforationDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${selectedSeats.length} boleto(s) × \$${unitPrice.toStringAsFixed(0)} MXN', style: theme.textTheme.bodyMedium),
                    Text('\$${totalAmount.toStringAsFixed(2)} MXN', style: AppTypography.price),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total a pagar', style: theme.textTheme.titleMedium),
                    Text('\$${totalAmount.toStringAsFixed(2)} MXN', style: theme.textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppPrimaryButton(
                  label: 'Continuar al pago',
                  icon: Icons.confirmation_number_outlined,
                  isLoading: isSubmitting,
                  onPressed: selectedSeats.isEmpty ? null : onConfirm,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

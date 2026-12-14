import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../models/reservation_model.dart';
import 'deterministic_qr_painter.dart';
import 'ticket_perforation.dart';

class DigitalTicketCard extends StatelessWidget {
  const DigitalTicketCard({
    super.key,
    required this.reservation,
    required this.onEnlargePass,
    required this.onCancel,
  });

  final ReservationModel reservation;
  final VoidCallback onEnlargePass;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width > 680;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: isWide
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _buildMainBody(context)),
                  const VerticalTicketDivider(),
                  SizedBox(width: 215, child: _buildQrStub(context)),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_buildMainBody(context), const HorizontalTicketDivider(), _buildQrStub(context)],
            ),
    );
  }

  Widget _buildMainBody(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = reservation.isValidated
        ? AppColors.info
        : (reservation.isConfirmed ? AppColors.success : AppColors.textMuted);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TicketPosterThumb(posterUrl: reservation.posterUrl),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    TicketBadgePill(text: reservation.statusLabel, accent: statusColor, tinted: true),
                    TicketBadgePill(text: reservation.isSnackOnly ? 'PARA LLEVAR' : reservation.format, accent: AppColors.accentWarm, tinted: false),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(reservation.movieTitle, style: theme.textTheme.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (reservation.duration.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text('${reservation.classification} · ${reservation.duration}', style: theme.textTheme.bodySmall),
                ],
                const SizedBox(height: AppSpacing.sm),
                _metaRow(context, Icons.location_on_outlined, reservation.isSnackOnly ? 'Recoge en ${reservation.cinemaName}' : '${reservation.cinemaName} · ${reservation.roomName}'),
                const SizedBox(height: 4),
                _metaRow(context, Icons.calendar_today_outlined, reservation.isSnackOnly ? reservation.showtimeDate : '${reservation.showtimeDate} · ${reservation.showtimeTime}'),
                const SizedBox(height: AppSpacing.sm),
                if (!reservation.isSnackOnly) Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: reservation.seatCodes.isEmpty
                      ? [const TicketBadgePill(text: 'Asientos liberados', accent: AppColors.textMuted, tinted: false)]
                      : reservation.seatCodes.map((s) => Chip(label: Text(s), visualDensity: VisualDensity.compact)).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrStub(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(reservation.reservationCode, style: AppTypography.price),
          const SizedBox(height: AppSpacing.sm),
          DeterministicQrCode(code: reservation.reservationCode, size: 96),
          const SizedBox(height: AppSpacing.sm),
          if (reservation.snackLines.isNotEmpty)
            Text('Dulcería: ${reservation.snackLines.join(', ')}', style: theme.textTheme.bodySmall),
          if (reservation.hasDiscount) ...[
            Text(
              '\$${reservation.subtotal.toStringAsFixed(2)} MXN',
              style: theme.textTheme.bodySmall?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: AppColors.textMuted,
              ),
            ),
            Text(
              reservation.discountLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          Text(
            '\$${reservation.totalAmount.toStringAsFixed(2)} MXN',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: onEnlargePass,
            icon: const Icon(Icons.qr_code_2_rounded, size: 15),
            label: const Text('Ampliar Pase'),
          ),
          if (reservation.isConfirmed)
            TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(foregroundColor: AppColors.error, visualDensity: VisualDensity.compact),
              child: const Text('Cancelar'),
            ),
        ],
      ),
    );
  }

  Widget _metaRow(BuildContext context, IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.accentWarm),
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: Text(label, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../models/reservation_model.dart';
import 'deterministic_qr_painter.dart';
import 'ticket_perforation.dart';

class EnlargedPassDialog extends StatelessWidget {
  const EnlargedPassDialog({super.key, required this.reservation});

  final ReservationModel reservation;

  static Future<void> show(BuildContext context, ReservationModel reservation) {
    return showDialog<void>(
      context: context,
      builder: (_) => EnlargedPassDialog(reservation: reservation),
    );
  }

  Future<void> _copyCode(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: reservation.reservationCode));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Código ${reservation.reservationCode} copiado.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = reservation.isValidated
        ? AppColors.info
        : (reservation.isConfirmed ? AppColors.success : AppColors.textMuted);

    return PointerInterceptor(
      child: Dialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: AppColors.border),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text('Pase Digital de Acceso', style: theme.textTheme.titleLarge),
                        const SizedBox(width: AppSpacing.sm),
                        TicketBadgePill(text: reservation.statusLabel, accent: statusColor, tinted: true),
                      ],
                    ),
                    IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close, size: 18)),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                DeterministicQrCode(code: reservation.reservationCode, size: 188),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(reservation.reservationCode, style: AppTypography.price),
                    TextButton.icon(
                      onPressed: () => _copyCode(context),
                      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                      icon: const Icon(Icons.copy_rounded, size: 14),
                      label: const Text('Copiar código'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(reservation.movieTitle, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.xs),
                Text(reservation.isSnackOnly ? 'Recoge en ${reservation.cinemaName}' : '${reservation.cinemaName} · ${reservation.roomName} (${reservation.format})', style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
                Text(reservation.isSnackOnly ? reservation.showtimeDate : '${reservation.showtimeDate} · ${reservation.showtimeTime}', style: theme.textTheme.bodySmall),
                if (reservation.snackLines.isNotEmpty)
                  Text('Dulcería: ${reservation.snackLines.join(', ')}', style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.md),
                if (reservation.seatCodes.isNotEmpty)
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: reservation.seatCodes.map((s) => Chip(label: Text(s), visualDensity: VisualDensity.compact)).toList(),
                  ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cerrar')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ReservationConfirmedDialog extends StatelessWidget {
  const ReservationConfirmedDialog({super.key, required this.reservation});

  final ReservationModel reservation;

  static Future<String?> show(BuildContext context, ReservationModel reservation) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ReservationConfirmedDialog(reservation: reservation),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PointerInterceptor(
      child: Dialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: AppColors.success),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 42),
                const SizedBox(height: AppSpacing.sm),
                Text(reservation.isSnackOnly ? '¡Pedido Confirmado!' : '¡Reservación Confirmada!', style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.xs),
                Text(reservation.movieTitle, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.md),
                DeterministicQrCode(code: reservation.reservationCode, size: 148),
                const SizedBox(height: AppSpacing.sm),
                Text(reservation.reservationCode, style: AppTypography.price),
                const SizedBox(height: AppSpacing.xs),
                Text('${reservation.isSnackOnly ? 'Recoge en ${reservation.cinemaName}' : 'Asientos: ${reservation.seatCodes.join(', ')}'} · Total: \$${reservation.totalAmount.toStringAsFixed(2)} MXN', style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
                if (reservation.snackLines.isNotEmpty)
                  Text('Dulcería: ${reservation.snackLines.join(', ')}', style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop('billboard'),
                        child: Text(reservation.isSnackOnly ? 'Cerrar' : 'Ir a Cartelera'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.of(context).pop('tickets'),
                        icon: const Icon(Icons.confirmation_number_outlined, size: 16),
                        label: const Text('Ver Mis Boletos'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CancelReservationDialog extends StatelessWidget {
  const CancelReservationDialog({super.key, required this.reservation});

  final ReservationModel reservation;

  static Future<bool> show(BuildContext context, ReservationModel reservation) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (_) => CancelReservationDialog(reservation: reservation),
    );
    return res ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PointerInterceptor(
      child: AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text('¿Cancelar esta reservación?', style: theme.textTheme.titleLarge),
        content: Text(
          reservation.isSnackOnly
              ? 'Se cancelará tu pedido de dulcería (${reservation.reservationCode}). Esta acción no se puede deshacer.'
              : 'Se liberarán los asientos de "${reservation.movieTitle}" (${reservation.reservationCode}). Esta acción no se puede deshacer.',
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Mantener boleto')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Sí, cancelar')),
        ],
      ),
    );
  }
}

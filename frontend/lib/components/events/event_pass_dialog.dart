import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../models/event_model.dart';

class EventPassDialog extends StatelessWidget {
  const EventPassDialog({
    super.key,
    required this.event,
    required this.passCode,
  });

  final EventModel event;
  final String passCode;

  static Future<bool> show(
    BuildContext context, {
    required EventModel event,
    required String passCode,
  }) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (_) => EventPassDialog(event: event, passCode: passCode),
    );
    return res ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pase Especial de Evento', style: theme.textTheme.titleLarge),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(event.title, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${event.formattedDate} · ${event.formattedTime} · ${event.cinemaName ?? 'CineHUB Durango'}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: const Icon(Icons.qr_code_2_rounded, size: 112, color: AppColors.darkBackground),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(child: Text(passCode, style: theme.textTheme.titleMedium?.copyWith(color: AppColors.secondary))),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total del pase', style: theme.textTheme.bodyMedium),
                  Text(event.formattedPrice, style: AppTypography.price),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(true),
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('Confirmar Pase'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


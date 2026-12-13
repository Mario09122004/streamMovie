import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/ticket_validation_result.dart';

class TicketValidationResultCard extends StatelessWidget {
  const TicketValidationResultCard({
    super.key,
    this.result,
    this.errorMessage,
    required this.onScanNext,
  });

  final TicketValidationResult? result;
  final String? errorMessage;
  final VoidCallback onScanNext;

  @override
  Widget build(BuildContext context) {
    if (result != null) return _buildAuthorized(context, result!);
    if (errorMessage != null) return _buildDenied(context, errorMessage!);
    return const SizedBox.shrink();
  }

  Widget _buildAuthorized(BuildContext context, TicketValidationResult data) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.success),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_rounded, color: AppColors.success, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Text('✓ ACCESO AUTORIZADO', style: theme.textTheme.titleMedium?.copyWith(color: AppColors.success)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: SizedBox(
                  width: 50,
                  height: 74,
                  child: data.posterUrl != null
                      ? Image.network(data.posterUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _fallback())
                      : _fallback(),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data.movieTitle, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(data.format.isEmpty ? data.cinemaName : '${data.cinemaName} · ${data.roomName} (${data.format})', style: theme.textTheme.bodySmall),
                    if (data.date.isNotEmpty) Text('${data.date} · ${data.time} hrs', style: theme.textTheme.bodySmall),
                    Text('Titular: ${data.holderName}', style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textPrimary)),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      children: data.seats.map((s) => Chip(label: Text(s), visualDensity: VisualDensity.compact)).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (data.snacks.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('Entregar en dulcería: ${data.snacks.join(', ')}', style: theme.textTheme.titleMedium),
          ],
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: onScanNext,
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
            label: const Text('Escanear siguiente'),
          ),
        ],
      ),
    );
  }

  Widget _buildDenied(BuildContext context, String message) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.block_rounded, color: AppColors.error, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Text('✕ ACCESO DENEGADO', style: theme.textTheme.titleMedium?.copyWith(color: AppColors.error)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: onScanNext,
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
            label: const Text('Escanear siguiente'),
          ),
        ],
      ),
    );
  }

  Widget _fallback() => Container(
        color: AppColors.darkSurfaceElevated,
        alignment: Alignment.center,
        child: const Icon(Icons.movie_outlined, color: AppColors.textMuted),
      );
}


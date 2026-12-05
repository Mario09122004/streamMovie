import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class HorizontalTicketDivider extends StatelessWidget {
  const HorizontalTicketDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          _notch(const BorderRadius.horizontal(right: Radius.circular(10))),
          Expanded(
            child: SizedBox(
              height: 1,
              child: CustomPaint(painter: _DashedLinePainter(vertical: false)),
            ),
          ),
          _notch(const BorderRadius.horizontal(left: Radius.circular(10))),
        ],
      ),
    );
  }

  Widget _notch(BorderRadius radius) => Container(
        width: 10,
        height: 20,
        decoration: BoxDecoration(color: AppColors.darkBackground, borderRadius: radius, border: Border.all(color: AppColors.border)),
      );
}

class VerticalTicketDivider extends StatelessWidget {
  const VerticalTicketDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      child: Column(
        children: [
          _notch(const BorderRadius.vertical(bottom: Radius.circular(10))),
          Expanded(
            child: SizedBox(
              width: 1,
              child: CustomPaint(painter: _DashedLinePainter(vertical: true)),
            ),
          ),
          _notch(const BorderRadius.vertical(top: Radius.circular(10))),
        ],
      ),
    );
  }

  Widget _notch(BorderRadius radius) => Container(
        width: 20,
        height: 10,
        decoration: BoxDecoration(color: AppColors.darkBackground, borderRadius: radius, border: Border.all(color: AppColors.border)),
      );
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.vertical});

  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 4.0;

    if (vertical) {
      var y = 0.0;
      final x = size.width / 2;
      while (y < size.height) {
        canvas.drawLine(Offset(x, y), Offset(x, (y + dash).clamp(0, size.height)), paint);
        y += dash + gap;
      }
    } else {
      var x = 0.0;
      final y = size.height / 2;
      while (x < size.width) {
        canvas.drawLine(Offset(x, y), Offset((x + dash).clamp(0, size.width), y), paint);
        x += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) => oldDelegate.vertical != vertical;
}

class TicketPosterThumb extends StatelessWidget {
  const TicketPosterThumb({super.key, this.posterUrl});

  final String? posterUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 95,
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        boxShadow: const [BoxShadow(color: AppColors.scrimDark, blurRadius: 10, offset: Offset(0, 4))],
      ),
      clipBehavior: Clip.antiAlias,
      child: posterUrl != null
          ? Image.network(posterUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _fallback())
          : _fallback(),
    );
  }

  Widget _fallback() => Container(
        color: AppColors.darkSurfaceElevated,
        alignment: Alignment.center,
        child: const Icon(Icons.movie_outlined, color: AppColors.textMuted, size: 32),
      );
}

class TicketBadgePill extends StatelessWidget {
  const TicketBadgePill({super.key, required this.text, required this.accent, required this.tinted});

  final String text;
  final Color accent;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
      decoration: BoxDecoration(
        color: tinted ? accent.withValues(alpha: 0.16) : AppColors.darkSurfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: accent.withValues(alpha: tinted ? 0.55 : 0.4)),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: accent)),
    );
  }
}

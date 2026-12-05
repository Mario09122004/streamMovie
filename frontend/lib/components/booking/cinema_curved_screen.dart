import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class CinemaCurvedScreen extends StatelessWidget {
  const CinemaCurvedScreen({
    super.key,
    required this.is3DView,
    required this.onToggleViewMode,
  });

  final bool is3DView;
  final VoidCallback onToggleViewMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: _ViewModePill(is3DView: is3DView, onTap: onToggleViewMode),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: 64,
          width: double.infinity,
          child: CustomPaint(painter: _CurvedScreenPainter()),
        ),
        Text(
          'PANTALLA',
          style: theme.textTheme.labelSmall?.copyWith(color: AppColors.textSecondary, letterSpacing: 3.8),
        ),
        Container(
          height: 28,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -1),
              radius: 1.15,
              colors: [AppColors.screenFloorLight, AppColors.scrimTransparent],
            ),
          ),
        ),
      ],
    );
  }
}

class _ViewModePill extends StatelessWidget {
  const _ViewModePill({required this.is3DView, required this.onTap});

  final bool is3DView;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.darkSurfaceElevated,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: is3DView ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(is3DView ? Icons.view_in_ar_rounded : Icons.grid_view_rounded, size: 14, color: is3DView ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: AppSpacing.xs),
            Text(is3DView ? 'Vista 3D' : 'Vista 2D', style: theme.textTheme.labelSmall?.copyWith(color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}

class _CurvedScreenPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final arc = Path()
      ..moveTo(w * 0.05, 20)
      ..quadraticBezierTo(w * 0.5, 2, w * 0.95, 20);
    final cone = Path.from(arc)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(
      cone,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.screenGlow.withValues(alpha: 0.14),
            AppColors.screenFloorLight.withValues(alpha: 0.06),
            AppColors.scrimTransparent,
          ],
        ).createShader(Rect.fromLTWH(0, 2, w, h)),
    );
    canvas.drawPath(
      arc,
      Paint()
        ..color = AppColors.screenGlow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(
      arc,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

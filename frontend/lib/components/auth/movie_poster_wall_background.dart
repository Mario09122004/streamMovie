import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class MoviePosterWallBackground extends StatefulWidget {
  const MoviePosterWallBackground({super.key, required this.posterUrls});

  final List<String> posterUrls;

  @override
  State<MoviePosterWallBackground> createState() =>
      _MoviePosterWallBackgroundState();
}

class _MoviePosterWallBackgroundState extends State<MoviePosterWallBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Matrix4 _buildWallTransform() {
    return Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateX(-0.32)
      ..rotateZ(-0.12)
      ..scaleByDouble(1.45, 1.45, 1.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipRect(
        child: Container(
          color: AppColors.darkBackground,
          child: AnimatedOpacity(
            opacity: widget.posterUrls.isEmpty ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            child: widget.posterUrls.isEmpty
                ? const SizedBox.shrink()
                : LayoutBuilder(
                    builder: (_, constraints) {
                      final vw = constraints.maxWidth;
                      final vh = constraints.maxHeight;
                      final useLandscapeGrid = vw >= 900 || vw > vh;
                      final cols = useLandscapeGrid ? 7 : 4;
                      final rows = useLandscapeGrid ? 4 : 7;
                      final canvasWidth = vw * 1.35;
                      final tileW =
                          (canvasWidth - (cols - 1) * AppSpacing.md) / cols;
                      final tileH = tileW * 1.5;
                      final gridHeight =
                          rows * tileH + (rows - 1) * AppSpacing.md;
                      final canvasHeight =
                          gridHeight > vh * 1.4 ? gridHeight : vh * 1.4;

                      return OverflowBox(
                        minWidth: canvasWidth,
                        maxWidth: canvasWidth,
                        minHeight: canvasHeight,
                        maxHeight: canvasHeight,
                        alignment: Alignment.center,
                        child: Transform(
                          alignment: Alignment.center,
                          transform: _buildWallTransform(),
                          child: GridView.builder(
                            clipBehavior: Clip.none,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              mainAxisSpacing: AppSpacing.md,
                              crossAxisSpacing: AppSpacing.md,
                              childAspectRatio: 2 / 3,
                            ),
                            itemCount: cols * rows,
                            itemBuilder: (_, idx) => _PosterBlock3D(
                              controller: _controller,
                              row: idx ~/ cols,
                              col: idx % cols,
                              imageUrl: widget
                                  .posterUrls[idx % widget.posterUrls.length],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _PosterBlock3D extends StatelessWidget {
  const _PosterBlock3D({
    required this.controller,
    required this.row,
    required this.col,
    required this.imageUrl,
  });

  final AnimationController controller;
  final int row;
  final int col;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final poster = ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(color: AppColors.darkSurface),
      ),
    );

    return AnimatedBuilder(
      animation: controller,
      child: poster,
      builder: (_, child) {
        final wave = math.sin(
          (controller.value * 2 * math.pi) - (row * 0.6) - (col * 0.5),
        );
        final elevation = (wave + 1) * 0.5;
        final rimStrength = elevation > 0.5 ? (elevation - 0.5) * 2 : 0.0;
        final topBorderColor = Color.lerp(
          AppColors.border,
          AppColors.textPrimary,
          rimStrength * 0.35,
        )!;
        final blockMatrix = Matrix4.identity()
          ..translateByDouble(
            -10.0 * elevation,
            -10.0 * elevation,
            -24.0 * elevation,
            1.0,
          );

        return Transform(
          alignment: Alignment.center,
          transform: blockMatrix,
          child: Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              Positioned(
                left: 3.0 * elevation,
                top: 7.0 * elevation,
                right: -3.0 * elevation,
                bottom: -7.0 * elevation,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.darkBackground,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: AppColors.darkSurfaceElevated.withValues(
                        alpha: 0.75 * elevation,
                      ),
                    ),
                    boxShadow: elevation <= 0.02
                        ? null
                        : [
                            BoxShadow(
                              color: AppColors.scrimDark.withValues(
                                alpha: 0.78 * elevation,
                              ),
                              blurRadius: 20 * elevation,
                              spreadRadius: 1.5 * elevation,
                              offset: Offset(14 * elevation, 18 * elevation),
                            ),
                          ],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: topBorderColor),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      child!,
                      if (rimStrength > 0)
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.center,
                                colors: [
                                  AppColors.textPrimary.withValues(
                                    alpha: 0.14 * rimStrength,
                                  ),
                                  AppColors.scrimTransparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

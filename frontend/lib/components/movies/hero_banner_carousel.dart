import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/movie_model.dart';
import 'hero_banner_slide.dart';

class HeroBannerCarousel extends StatefulWidget {
  const HeroBannerCarousel({
    super.key,
    required this.movies,
    required this.onReserve,
    required this.onWatchTrailer,
  });

  final List<MovieModel> movies;
  final ValueChanged<MovieModel> onReserve;
  final ValueChanged<MovieModel> onWatchTrailer;

  @override
  State<HeroBannerCarousel> createState() => _HeroBannerCarouselState();
}

class _HeroBannerCarouselState extends State<HeroBannerCarousel> {
  final _controller = PageController();
  Timer? _timer;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || widget.movies.length <= 1 || !_controller.hasClients) return;
      final next = (_current + 1) % widget.movies.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void didUpdateWidget(covariant HeroBannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.movies.isNotEmpty && _current >= widget.movies.length) {
      _current = 0;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWideDesktop = MediaQuery.sizeOf(context).width > 900;
    return SizedBox(
      height: isWideDesktop ? 500 : 380,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.movies.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (_, idx) {
              final movie = widget.movies[idx];
              return HeroBannerSlide(
                movie: movie,
                onReserve: () => widget.onReserve(movie),
                onWatchTrailer: () => widget.onWatchTrailer(movie),
              );
            },
          ),
          if (widget.movies.length > 1)
            Positioned(
              right: AppSpacing.xl,
              bottom: AppSpacing.md,
              child: Row(
                children: List.generate(widget.movies.length, (i) {
                  final active = i == _current;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(left: AppSpacing.xs),
                    width: active ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.textMuted,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}


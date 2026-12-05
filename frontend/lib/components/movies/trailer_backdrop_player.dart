import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'trailer_player_stub.dart'
    if (dart.library.js_interop) 'trailer_player_web.dart';

class TrailerBackdropPlayer extends StatefulWidget {
  const TrailerBackdropPlayer({
    super.key,
    this.backdropUrl,
    this.trailerUrl,
    required this.showVideo,
    this.isModalOpen = false,
  });

  final String? backdropUrl;
  final String? trailerUrl;
  final bool showVideo;
  final bool isModalOpen;

  @override
  State<TrailerBackdropPlayer> createState() => _TrailerBackdropPlayerState();
}

class _TrailerBackdropPlayerState extends State<TrailerBackdropPlayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  TrailerEmbedHandle? _embedHandle;
  String? _activeVideoId;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _syncIframe();
  }

  @override
  void didUpdateWidget(TrailerBackdropPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trailerUrl != widget.trailerUrl || oldWidget.showVideo != widget.showVideo) {
      _syncIframe();
    } else if (oldWidget.isModalOpen != widget.isModalOpen) {
      _embedHandle?.setPointerBlocked(widget.isModalOpen);
    }
  }

  void _syncIframe() {
    final videoId = _extractYoutubeId(widget.trailerUrl);
    final shouldShow = kIsWeb && widget.showVideo && videoId != null;
    if (!shouldShow) {
      _disposeIframe();
      return;
    }
    if (_activeVideoId != videoId) {
      _disposeIframe();
      _activeVideoId = videoId;
      _embedHandle = createPlatformTrailerIframe(videoId);
    }
    _embedHandle?.setPointerBlocked(widget.isModalOpen);
  }

  void _disposeIframe() {
    _embedHandle?.dispose();
    _embedHandle = null;
    _activeVideoId = null;
  }

  @override
  void dispose() {
    _disposeIframe();
    _pulse.dispose();
    super.dispose();
  }

  String? _extractYoutubeId(String? url) {
    if (url == null || url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.queryParameters.containsKey('v')) return uri.queryParameters['v'];
    if (uri.host.contains('youtu.be') && uri.pathSegments.isNotEmpty) return uri.pathSegments.first;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: Tween<double>(begin: 0.72, end: 1.0).animate(_pulse),
          child: widget.backdropUrl != null
              ? Image.network(
                  widget.backdropUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(color: AppColors.darkSurface),
                )
              : Container(color: AppColors.darkSurface),
        ),
        if (_embedHandle != null)
          Visibility(
            visible: !widget.isModalOpen,
            maintainState: true,
            child: _embedHandle!.widget,
          ),
      ],
    );
  }
}

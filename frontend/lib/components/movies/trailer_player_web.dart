import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

int _embedSeq = 0;

class TrailerEmbedHandle {
  const TrailerEmbedHandle({
    required this.widget,
    required this.dispose,
    required this.setPointerBlocked,
  });

  final Widget widget;
  final VoidCallback dispose;
  final ValueChanged<bool> setPointerBlocked;
}

TrailerEmbedHandle createPlatformTrailerIframe(String videoId) {
  _embedSeq++;
  final viewType = 'yt-trailer-$videoId-$_embedSeq';
  web.HTMLIFrameElement? activeIframe;
  var pointerBlocked = false;

  void applyPointerState(web.HTMLIFrameElement? el) {
    if (el == null) return;
    el.style.pointerEvents = pointerBlocked ? 'none' : 'auto';
    el.style.visibility = pointerBlocked ? 'hidden' : 'visible';
  }

  ui_web.platformViewRegistry.registerViewFactory(viewType, (int _) {
    final iframe = web.HTMLIFrameElement()
      ..src =
          'https://www.youtube.com/embed/$videoId?autoplay=1&mute=1&playsinline=1&rel=0&modestbranding=1&iv_load_policy=3'
      ..allow = 'autoplay; encrypted-media; fullscreen'
      ..allowFullscreen = true;
    iframe.style
      ..border = 'none'
      ..width = '100%'
      ..height = '100%';
    activeIframe = iframe;
    applyPointerState(activeIframe);
    return iframe;
  });

  return TrailerEmbedHandle(
    widget: HtmlElementView(viewType: viewType),
    setPointerBlocked: (blocked) {
      pointerBlocked = blocked;
      applyPointerState(activeIframe);
    },
    dispose: () {
      activeIframe?.src = 'about:blank';
      activeIframe?.remove();
      activeIframe = null;
    },
  );
}

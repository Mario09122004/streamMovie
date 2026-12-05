import 'package:flutter/material.dart';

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
  return TrailerEmbedHandle(
    widget: const SizedBox.shrink(),
    dispose: () {},
    setPointerBlocked: (_) {},
  );
}

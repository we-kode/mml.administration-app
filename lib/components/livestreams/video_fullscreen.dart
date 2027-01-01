import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/livestreams/livestream_preview_controller.dart';
import 'package:mml_admin/components/livestreams/livestream_video_player.dart';
import 'package:window_manager/window_manager.dart';

/// Shows the video of a livestream preview with its controls over the whole
/// window, which is switched to full screen. The button of the player or Esc
/// leaves it.
class VideoFullscreen extends StatelessWidget {
  /// Playback, whose video is shown.
  final LivestreamPreviewController controller;

  /// WHEP address of the livestream.
  final Uri url;

  /// Initializes the view.
  const VideoFullscreen({
    super.key,
    required this.controller,
    required this.url,
  });

  /// Switches the window to full screen and shows the video of the
  /// [controller] above everything, until it is left.
  static Future<void> show(
    BuildContext context,
    LivestreamPreviewController controller,
    Uri url,
  ) async {
    var window = _currentWindow();
    var wasFullScreen = window?.isFullScreen ?? false;
    window?.isFullScreen = true;
    try {
      await Navigator.of(context, rootNavigator: true).push(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) =>
              VideoFullscreen(controller: controller, url: url),
          transitionsBuilder: (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    } finally {
      if (!wasFullScreen) {
        window?.isFullScreen = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    void close() => Navigator.pop(context);
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
      child: Focus(
        autofocus: true,
        child: Material(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => LivestreamVideoPlayer(
              controller: controller,
              url: url,
              fullscreen: true,
              onFullscreen: close,
            ),
          ),
        ),
      ),
    );
  }
}

/// Returns the window of the app or null, where no native window exists, as
/// in widget tests.
Window? _currentWindow() {
  try {
    return WindowManager.instance.getCurrent();
  } on ArgumentError {
    return null;
  }
}

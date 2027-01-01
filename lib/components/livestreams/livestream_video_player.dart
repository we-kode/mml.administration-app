import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/livestreams/livestream_preview_controller.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Shows the video of a livestream preview with the controls as overlay: play
/// or pause and opening or leaving the full screen. While the video plays,
/// the overlay hides after [hideAfter]; moving the mouse or a click shows it
/// again.
class LivestreamVideoPlayer extends StatefulWidget {
  /// Time after which the overlay hides, while the video plays.
  static const Duration hideAfter = Duration(seconds: 3);

  /// Playback, whose video is shown.
  final LivestreamPreviewController controller;

  /// WHEP address of the livestream, which is played again.
  final Uri url;

  /// Whether the player is shown in full screen.
  final bool fullscreen;

  /// Opens or leaves the full screen.
  final VoidCallback onFullscreen;

  /// Initializes the player.
  const LivestreamVideoPlayer({
    super.key,
    required this.controller,
    required this.url,
    required this.onFullscreen,
    this.fullscreen = false,
  });

  @override
  State<LivestreamVideoPlayer> createState() => _LivestreamVideoPlayerState();
}

class _LivestreamVideoPlayerState extends State<LivestreamVideoPlayer> {
  bool _shown = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_show);
    _show();
  }

  @override
  void didUpdateWidget(LivestreamVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_show);
      widget.controller.addListener(_show);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_show);
    _timer?.cancel();
    super.dispose();
  }

  void _show() {
    _timer?.cancel();
    _timer = null;
    if (!_shown && mounted) {
      setState(() => _shown = true);
    }
    if (widget.controller.playing) {
      _timer = Timer(LivestreamVideoPlayer.hideAfter, () {
        if (mounted) {
          setState(() => _shown = false);
        }
      });
    }
  }

  void _tapped() {
    if (_shown && _timer != null) {
      _timer!.cancel();
      _timer = null;
      setState(() => _shown = false);
    } else {
      _show();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final controller = widget.controller;
    final player = controller.player;
    final playing = controller.playing;
    final style = IconButton.styleFrom(
      backgroundColor: scheme.secondaryContainer.withValues(alpha: _overlay),
    );
    return MouseRegion(
      onHover: (_) => _show(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tapped,
        child: ColoredBox(
          color: scheme.scrim,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (player != null && playing)
                RTCVideoView(
                  player.renderer,
                  objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitContain,
                ),
              IgnorePointer(
                ignoring: !_shown,
                child: AnimatedOpacity(
                  opacity: _shown ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Padding(
                    padding: EdgeInsets.all(
                      widget.fullscreen ? WkdSpace.s4 : WkdSpace.s2,
                    ),
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: IconButton.filledTonal(
                            style: style,
                            iconSize: _playIconSize,
                            tooltip: playing
                                ? locales.livestreamPause
                                : locales.livestreamPlay,
                            onPressed: controller.connecting
                                ? null
                                : () => controller.toggle(
                                    widget.url,
                                    video: true,
                                  ),
                            icon: Icon(
                              playing ? Symbols.pause : Symbols.play_arrow,
                              fill: 1,
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: IconButton.filledTonal(
                            style: style,
                            tooltip: widget.fullscreen
                                ? locales.livestreamFullscreenExit
                                : locales.livestreamFullscreen,
                            onPressed: widget.onFullscreen,
                            icon: Icon(
                              widget.fullscreen
                                  ? Symbols.fullscreen_exit
                                  : Symbols.fullscreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opacity of the buttons, which lets the video shine through a little.
const double _overlay = 0.72;

/// Size of the icon of the play button (2.25rem).
const double _playIconSize = WkdSpace.s4 * 2.25;

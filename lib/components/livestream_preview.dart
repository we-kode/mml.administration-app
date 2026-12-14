import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/livestream_level_bar.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/livestreams/whep_player.dart';
import 'package:mml_admin/types/whep_failure.dart';

/// Shows the loudness of a livestream over the full width, while it is
/// [online], with a button, with
/// which admins listen to or watch it in real time, and [actions]. Without
/// WebRTC only the loudness and the [actions] are shown.
class LivestreamPreview extends StatefulWidget {
  /// Id of the livestream.
  final String id;

  /// WHEP address of the livestream.
  final Uri url;

  /// Whether the livestream sends video.
  final bool video;

  /// Whether the source of the livestream sends, so its loudness is measured.
  final bool online;

  /// Widgets shown after the listen button.
  final List<Widget> actions;

  /// Initializes the preview.
  const LivestreamPreview({
    super.key,
    required this.id,
    required this.url,
    required this.video,
    required this.online,
    this.actions = const [],
  });

  @override
  State<LivestreamPreview> createState() => _LivestreamPreviewState();
}

class _LivestreamPreviewState extends State<LivestreamPreview> {
  WhepPlayer? _player;
  bool _available = true;
  bool _playing = false;
  bool _connecting = false;
  WhepFailure? _failure;

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player?.stop();
      setState(() => _playing = false);
      return;
    }

    setState(() {
      _connecting = true;
      _failure = null;
    });
    try {
      _player ??= WhepPlayer();
      await _player!.start(widget.url, video: widget.video);
      _playing = true;
    } on WhepFailure catch (e) {
      _failure = e;
    } on MissingPluginException {
      _available = false;
    } on PlatformException {
      _available = false;
    } finally {
      if (mounted) {
        setState(() => _connecting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final level = Expanded(
      child: widget.online
          ? LivestreamLevelBar(id: widget.id, width: double.infinity)
          : const SizedBox.shrink(),
    );
    if (!_available) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [level, const SizedBox(width: 16), ...widget.actions]),
          const SizedBox(height: 8),
          Text(locales.livestreamPreviewUnavailable),
        ],
      );
    }

    final label = _playing
        ? locales.livestreamPreviewStop
        : widget.video
        ? locales.livestreamPreviewWatch
        : locales.livestreamPreviewListen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            level,
            const SizedBox(width: 16),
            IconButton.filledTonal(
              tooltip: label,
              onPressed: _connecting ? null : _toggle,
              icon: _connecting
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      widget.video
                          ? (_playing ? Symbols.videocam_off : Symbols.videocam)
                          : (_playing
                                ? Symbols.headset_off
                                : Symbols.headphones),
                    ),
            ),
            for (final action in widget.actions) ...[
              const SizedBox(width: 8),
              action,
            ],
          ],
        ),
        if (_failure != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(switch (_failure!) {
              WhepFailure.offline => locales.livestreamPreviewOffline,
              WhepFailure.unauthorized => locales.forbidden,
              WhepFailure.network => locales.livestreamPreviewFailed,
            }, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        if (_playing && widget.video)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: RTCVideoView(
                _player!.renderer,
                objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitContain,
              ),
            ),
          ),
      ],
    );
  }
}

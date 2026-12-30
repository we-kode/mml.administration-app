import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/livestreams/whep_player.dart';
import 'package:mml_admin/types/livestreams/whep_failure.dart';

/// Plays a livestream in real time for the admin, shared by the listen button
/// in the header of the form and the preview below it.
class LivestreamPreviewController extends ChangeNotifier {
  WhepPlayer? _player;
  bool _disposed = false;

  /// Whether the livestream plays.
  bool playing = false;

  /// Whether the playback is being connected.
  bool connecting = false;

  /// Whether the playback is available; false without WebRTC.
  bool available = true;

  /// Why the last start failed, or null.
  WhepFailure? failure;

  /// Renderer of the video, once a video plays.
  WhepPlayer? get player => _player;

  /// Starts the livestream at the WHEP [url] or stops it, if it plays.
  Future<void> toggle(Uri url, {required bool video}) async {
    if (playing) {
      await _player?.stop();
      playing = false;
      _notify();
      return;
    }

    connecting = true;
    failure = null;
    _notify();
    try {
      _player ??= WhepPlayer();
      await _player!.start(url, video: video);
      playing = true;
    } on WhepFailure catch (e) {
      failure = e;
    } on MissingPluginException {
      available = false;
    } on PlatformException {
      available = false;
    } finally {
      connecting = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _player?.dispose();
    super.dispose();
  }
}

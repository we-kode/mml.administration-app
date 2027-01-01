import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:mml_admin/services/account/auth.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/common/secure_storage.dart';

/// Plays one record at a time from the stream of the server, so admins can
/// check records.
class RecordPlayerService {
  static final RecordPlayerService _instance =
      RecordPlayerService.withDependencies(
        createPlayer: () {
          JustAudioMediaKit.ensureInitialized();
          // The local proxy of just_audio connects to the server with Dart,
          // since libmpv on Windows cannot connect with TLS 1.3 only. Released
          // macOS apps send the headers natively like the mobile app.
          return AudioPlayer(
            useProxyForRequestHeaders: !kReleaseMode || !Platform.isMacOS,
          );
        },
        accessToken: (margin) =>
            AuthService.getInstance().validAccessToken(margin: margin),
        read: SecureStorageService.getInstance().get,
        showError: (error) {
          var messenger = MessengerService.getInstance();
          messenger.showMessage(messenger.unexpectedError(error));
        },
      );

  /// Validity a token needs at least, when a record is opened.
  static const Duration openMargin = Duration(minutes: 5);

  /// Validity a token needs at least, when the stream is moved. A shorter
  /// validity opens the stream again with a new token.
  static const Duration seekMargin = Duration(minutes: 1);

  final AudioPlayer Function() _createPlayer;
  final Future<String?> Function(Duration margin) _accessToken;
  final Future<String?> Function(StorageKey key) _read;
  final void Function(String error) _showError;

  AudioPlayer? _player;
  final List<StreamSubscription> _subscriptions = [];
  String? _token;
  bool _retried = false;

  /// Id of the loaded record or null if none is loaded.
  final ValueNotifier<String?> current = ValueNotifier(null);

  /// Whether the loaded record plays.
  final ValueNotifier<bool> playing = ValueNotifier(false);

  /// Position in the loaded record.
  final ValueNotifier<Duration> position = ValueNotifier(Duration.zero);

  /// Duration of the loaded record.
  final ValueNotifier<Duration> duration = ValueNotifier(Duration.zero);

  /// Initializes the service with the [createPlayer] function, the source of
  /// the [accessToken] valid for a margin, the [read] function of the secure
  /// storage and the function, which shows an error to the admin.
  @visibleForTesting
  RecordPlayerService.withDependencies({
    required AudioPlayer Function() createPlayer,
    required Future<String?> Function(Duration margin) accessToken,
    required Future<String?> Function(StorageKey key) read,
    required void Function(String error) showError,
  }) : _createPlayer = createPlayer,
       _accessToken = accessToken,
       _read = read,
       _showError = showError;

  /// Returns the singleton instance of the [RecordPlayerService].
  static RecordPlayerService getInstance() {
    return _instance;
  }

  /// Records, whose forms are open.
  final Map<String, int> _forms = {};

  /// Registers an open form of the record with the [recordId]. A paused
  /// record is stopped, once no form of it is open.
  void formOpened(String recordId) =>
      _forms[recordId] = (_forms[recordId] ?? 0) + 1;

  /// Unregisters a form of the record with the [recordId], see [formOpened].
  /// The paused record is stopped after the current frame, because forms
  /// close while the widget tree is locked.
  void formClosed(String recordId) {
    var count = (_forms[recordId] ?? 1) - 1;
    count > 0 ? _forms[recordId] = count : _forms.remove(recordId);
    scheduleMicrotask(() {
      if (!_forms.containsKey(recordId) &&
          current.value == recordId &&
          !playing.value) {
        unawaited(stop());
      }
    });
  }

  /// Plays or pauses the record with the [recordId]. Another loaded record is
  /// stopped. Pausing a record without open form stops it.
  Future<void> toggle(String recordId) async {
    if (current.value == recordId && _player != null) {
      if (!_player!.playing) {
        unawaited(_player!.play());
      } else if (_forms.containsKey(recordId)) {
        await _player!.pause();
      } else {
        await stop();
      }
      return;
    }

    current.value = recordId;
    position.value = Duration.zero;
    duration.value = Duration.zero;
    _retried = false;
    await _open(recordId, Duration.zero);
  }

  /// Plays the record with the [recordId] from the [start] position. Another
  /// loaded record is stopped.
  Future<void> playFrom(String recordId, Duration start) async {
    if (current.value == recordId && _player != null) {
      await seek(start);
      if (!_player!.playing) {
        unawaited(_player!.play());
      }
      return;
    }

    current.value = recordId;
    position.value = start;
    duration.value = Duration.zero;
    _retried = false;
    await _open(recordId, start);
  }

  /// Moves the loaded record to the [target] position. A new request of the
  /// stream needs a valid token, so the stream is opened again with a new
  /// token, if the used one expires soon.
  Future<void> seek(Duration target) async {
    var recordId = current.value;
    if (recordId == null || _player == null) {
      return;
    }

    position.value = target;
    if (!_isFile(recordId) && await _accessToken(seekMargin) != _token) {
      await _open(recordId, target);
      return;
    }

    await _player!.seek(target);
  }

  /// Stops the playback and unloads the record.
  Future<void> stop() async {
    if (current.value == null) {
      return;
    }

    current.value = null;
    playing.value = false;
    position.value = Duration.zero;
    duration.value = Duration.zero;
    await _player?.stop();
  }

  Future<void> _open(String recordId, Duration start) async {
    var player = _ensurePlayer();
    if (_isFile(recordId)) {
      await _openFile(player, recordId, start);
      return;
    }

    var server = await _read(StorageKey.serverName);
    var token = await _accessToken(openMargin);
    var appKey = await _read(StorageKey.appKey);
    if (current.value != recordId) {
      return;
    }

    _token = token;
    try {
      await player.setUrl(
        'https://$server/api/v1.0/media/stream/$recordId',
        headers: {'Authorization': 'Bearer $token', 'App-Key': ?appKey},
        initialPosition: start,
      );
    } catch (e) {
      _onError(e);
      return;
    }

    if (current.value == recordId) {
      unawaited(player.play());
    }
  }

  /// Returns the id, under which the local file at the [path] is played like
  /// a record.
  static String fileId(String path) => Uri.file(path).toString();

  static bool _isFile(String recordId) => recordId.startsWith('file:');

  Future<void> _openFile(
    AudioPlayer player,
    String fileId,
    Duration start,
  ) async {
    try {
      await player.setFilePath(
        Uri.parse(fileId).toFilePath(),
        initialPosition: start,
      );
    } catch (e) {
      _onError(e);
      return;
    }

    if (current.value == fileId) {
      unawaited(player.play());
    }
  }

  AudioPlayer _ensurePlayer() {
    if (_player != null) {
      return _player!;
    }

    var player = _createPlayer();
    _subscriptions.addAll([
      player.playingStream.listen((value) => playing.value = value),
      player.positionStream.listen((value) => position.value = value),
      player.durationStream.listen((value) {
        duration.value = value ?? Duration.zero;
        if (duration.value > Duration.zero) _retried = false;
      }),
      player.processingStateStream.listen((state) {
        if (state == ProcessingState.completed) stop();
      }),
      player.playbackEventStream.listen((_) {}, onError: _onError),
    ]);
    _player = player;
    return player;
  }

  void _onError(Object error) {
    var recordId = current.value;
    if (recordId == null) {
      return;
    }

    if (!_retried) {
      _retried = true;
      _open(recordId, position.value);
      return;
    }

    _showError(error is PlayerException ? '${error.message}' : '$error');
    stop();
  }
}

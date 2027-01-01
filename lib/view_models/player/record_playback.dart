import 'package:flutter/foundation.dart';
import 'package:mml_admin/services/player/record_player.dart';

/// View model of the playback of one record. It keeps no state of its own, so
/// widgets create it, whenever they are built.
class RecordPlaybackViewModel {
  /// Id of the record.
  final String recordId;

  final RecordPlayerService _player;

  /// Initializes the view model. A custom [player] can be passed for tests.
  RecordPlaybackViewModel(this.recordId, {RecordPlayerService? player})
    : _player = player ?? RecordPlayerService.getInstance();

  /// Notifies, when another record is loaded.
  Listenable get loadChanges => _player.current;

  /// Notifies, when a record starts, pauses or is loaded.
  Listenable get playChanges =>
      Listenable.merge([_player.current, _player.playing]);

  /// Notifies, when the position or the loaded record changes.
  Listenable get positionChanges =>
      Listenable.merge([_player.current, _player.position, _player.duration]);

  /// Whether the record is loaded in the player.
  bool get isLoaded => _player.current.value == recordId;

  /// Whether the record plays.
  bool get isPlaying => isLoaded && _player.playing.value;

  /// Duration of the loaded record, zero until it is known.
  Duration get duration => _player.duration.value;

  /// Position in the loaded record.
  Duration get position => _player.position.value;

  /// Played share of the loaded record between 0 and 1.
  double get progress => duration == Duration.zero
      ? 0
      : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);

  /// Plays or pauses the record.
  Future<void> toggle() => _player.toggle(recordId);

  /// Plays the record from the [start] position.
  Future<void> playFrom(Duration start) => _player.playFrom(recordId, start);

  /// Moves the loaded record to the [target] position.
  Future<void> seek(Duration target) => _player.seek(target);

  /// Moves the loaded record to the [share] of its duration.
  void seekTo(double share) {
    if (duration != Duration.zero) {
      _player.seek(duration * share.clamp(0.0, 1.0));
    }
  }

  /// Registers an open form of the record, see [close].
  void open() => _player.formOpened(recordId);

  /// Unregisters a form of the record. A paused record is stopped with its
  /// last form.
  void close() => _player.formClosed(recordId);
}

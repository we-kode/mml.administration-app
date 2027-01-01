import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/services/player/record_player.dart';

class _Load {
  final String url;
  final Map<String, String>? headers;
  final Duration? start;

  _Load(this.url, this.headers, this.start);
}

class _FakePlayer extends Fake implements AudioPlayer {
  final playingEvents = StreamController<bool>.broadcast(sync: true);
  final durations = StreamController<Duration?>.broadcast(sync: true);
  final states = StreamController<ProcessingState>.broadcast(sync: true);
  final events = StreamController<PlaybackEvent>.broadcast(sync: true);
  final List<_Load> loads = [];
  final List<Duration?> seeks = [];
  Object? loadError;
  bool isPlaying = false;
  int plays = 0;
  int pauses = 0;
  int stops = 0;

  @override
  Stream<bool> get playingStream => playingEvents.stream;

  @override
  Stream<Duration> get positionStream => const Stream.empty();

  @override
  Stream<Duration?> get durationStream => durations.stream;

  @override
  Stream<ProcessingState> get processingStateStream => states.stream;

  @override
  Stream<PlaybackEvent> get playbackEventStream => events.stream;

  @override
  bool get playing => isPlaying;

  @override
  Future<Duration?> setUrl(
    String url, {
    Map<String, String>? headers,
    Duration? initialPosition,
    bool preload = true,
    dynamic tag,
  }) async {
    loads.add(_Load(url, headers, initialPosition));
    var error = loadError;
    loadError = null;
    if (error != null) throw error;
    return null;
  }

  @override
  Future<void> play() async {
    plays++;
    isPlaying = true;
  }

  @override
  Future<void> pause() async {
    pauses++;
    isPlaying = false;
  }

  @override
  Future<void> seek(Duration? position, {int? index}) async =>
      seeks.add(position);

  @override
  Future<void> stop() async => stops++;
}

void main() {
  late _FakePlayer player;
  late RecordPlayerService service;
  late List<String> errors;
  var token = 'a';
  final margins = <Duration>[];

  setUp(() {
    player = _FakePlayer();
    errors = [];
    token = 'a';
    margins.clear();
    service = RecordPlayerService.withDependencies(
      createPlayer: () => player,
      accessToken: (margin) async {
        margins.add(margin);
        return token;
      },
      read: (key) async => switch (key) {
        StorageKey.serverName => 'mml.example',
        StorageKey.appKey => 'key',
        _ => null,
      },
      showError: errors.add,
    );
  });

  test('opens the stream of the record with the token and plays it', () async {
    await service.toggle('r1');

    var load = player.loads.single;
    expect(load.url, 'https://mml.example/api/v1.0/media/stream/r1');
    expect(load.headers, {'Authorization': 'Bearer a', 'App-Key': 'key'});
    expect(margins, [RecordPlayerService.openMargin]);
    expect(player.plays, 1);
    expect(service.current.value, 'r1');
  });

  test('pauses the loaded record and replaces it by another one', () async {
    service.formOpened('r1');
    await service.toggle('r1');
    await service.toggle('r1');
    await service.toggle('r2');

    expect(player.pauses, 1);
    expect(player.loads.map((l) => l.url.split('/').last), ['r1', 'r2']);
    expect(service.current.value, 'r2');
  });

  test('stops a paused record without open form', () async {
    service.formOpened('r1');
    await service.toggle('r1');
    await service.toggle('r1');
    expect(service.current.value, 'r1');

    service.formClosed('r1');
    await pumpEventQueue();
    expect(service.current.value, isNull);

    await service.toggle('r1');
    await service.toggle('r1');
    expect(service.current.value, isNull);
    expect(player.pauses, 1);
  });

  test('stops at the end of the record', () async {
    await service.toggle('r1');

    player.states.add(ProcessingState.completed);
    await pumpEventQueue();

    expect(service.current.value, isNull);
    expect(player.stops, 1);
  });

  test('moves in the stream with a valid token', () async {
    await service.toggle('r1');

    await service.seek(const Duration(seconds: 30));

    expect(player.seeks, [const Duration(seconds: 30)]);
    expect(player.loads, hasLength(1));
    expect(margins.last, RecordPlayerService.seekMargin);
  });

  test('plays a record from a position', () async {
    await service.playFrom('r1', const Duration(seconds: 12));

    expect(player.loads.single.start, const Duration(seconds: 12));
    expect(player.plays, 1);
    expect(service.current.value, 'r1');

    await service.playFrom('r1', const Duration(seconds: 40));

    expect(player.loads, hasLength(1));
    expect(player.seeks, [const Duration(seconds: 40)]);
  });

  test('opens the stream again, when the token was renewed', () async {
    await service.toggle('r1');
    token = 'b';

    await service.seek(const Duration(seconds: 30));

    expect(player.seeks, isEmpty);
    expect(player.loads.last.headers!['Authorization'], 'Bearer b');
    expect(player.loads.last.start, const Duration(seconds: 30));
  });

  test('loads the stream again once, when loading fails', () async {
    player.loadError = PlayerException(401, 'Unauthorized', null);
    await service.toggle('r1');
    await pumpEventQueue();

    expect(player.loads, hasLength(2));
    expect(errors, isEmpty);
    expect(player.plays, 1);
  });

  test('reports an error, which occurs again', () async {
    await service.toggle('r1');

    player.events.addError(PlayerException(0, 'Connection lost', null));
    await pumpEventQueue();
    player.playingEvents.add(true);
    player.events.addError(PlayerException(0, 'Connection lost', null));
    await pumpEventQueue();

    expect(player.loads, hasLength(2));
    expect(errors, ['Connection lost']);
    expect(service.current.value, isNull);
  });

  test('allows another attempt after the record was loaded again', () async {
    await service.toggle('r1');

    player.events.addError(PlayerException(0, 'Connection lost', null));
    await pumpEventQueue();
    player.durations.add(const Duration(minutes: 3));
    player.events.addError(PlayerException(0, 'Connection lost', null));
    await pumpEventQueue();

    expect(player.loads, hasLength(3));
    expect(errors, isEmpty);
  });

  test('does nothing on stop without a record', () async {
    await service.stop();

    expect(player.stops, 0);
  });
}

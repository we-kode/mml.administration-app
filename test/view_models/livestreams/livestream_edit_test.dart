import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/livestreams/audio_device.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/models/livestreams/livestream_capabilities.dart';
import 'package:mml_admin/models/livestreams/livestream_channel.dart';
import 'package:mml_admin/models/livestreams/livestream_ingest.dart';
import 'package:mml_admin/models/livestreams/livestream_secret.dart';
import 'package:mml_admin/models/livestreams/livestream_source.dart';
import 'package:mml_admin/services/livestreams/livestreams.dart';
import 'package:mml_admin/types/livestreams/livestream_source_type.dart';
import 'package:mml_admin/view_models/livestreams/edit.dart';

/// Channel server with [count] channels named after their position, which
/// answers like the server in chunks.
class _FakeLivestreamService implements LivestreamService {
  _FakeLivestreamService(this.count);

  final int count;
  final List<int> requested = [];
  final List<String> removedSecrets = [];
  bool fail = false;

  @override
  Future<({List<LivestreamChannel> items, int totalCount})> getChannels(
    String url,
    String? apiKey,
    String? recordId, {
    int skip = 0,
    int take = 50,
  }) async {
    requested.add(skip);
    if (fail) {
      throw DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 502,
          data: {'code': 'SOURCE_UNAUTHORIZED'},
        ),
      );
    }

    return (
      items: [
        for (var i = skip; i < count && i < skip + take; i++)
          LivestreamChannel(id: 'c$i', name: 'Channel $i', live: i.isEven),
      ],
      totalCount: count,
    );
  }

  @override
  Future<void> removeSecret(String id) async => removedSecrets.add(id);

  final List<bool> deviceRequests = [];

  @override
  Future<List<AudioDevice>> getDevices({bool virtual = false}) async {
    deviceRequests.add(virtual);
    return [
      virtual
          ? AudioDevice(device: 'mml.monitor', name: 'Monitor of Null Output')
          : AudioDevice(device: 'hw:1,0', name: 'USB', channels: 4),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late LivestreamEditDialogViewModel vm;

  setUp(() {
    vm = LivestreamEditDialogViewModel()
      ..server = 'mml.example:5050'
      ..stream = Livestream(
        recordId: 'id1',
        title: ' Radio ',
        sourceType: LivestreamSourceType.httpPull,
        source: LivestreamSource(
          url: ' https://radio.example/stream ',
          device: 'hw:1,0',
          inputs: [1, 2],
          channel: 'c1',
          headerName: 'X-Key',
          onDemand: true,
        ),
      )
      ..stream.secret = LivestreamSecret(token: 'secret');
  });

  test('sends only the fields of internet radio', () {
    final json = vm.request().toJson();

    expect(json['title'], 'Radio');
    expect(json['sourceType'], 0);
    expect(json['source'], {
      'url': 'https://radio.example/stream',
      'headerName': 'X-Key',
      'onDemand': true,
    });
    expect(json['secret'], {'token': 'secret'});
  });

  test('sends no url and no credentials for sound cards', () {
    vm.stream.sourceType = LivestreamSourceType.localInput;

    final json = vm.request().toJson();

    expect(json['source'], {
      'device': 'hw:1,0',
      'inputs': [1, 2],
      'onDemand': false,
    });
    expect(json.containsKey('secret'), isFalse);
    expect(json['removeSecret'], isFalse);
  });

  test('sends the channel and api key of a channel server', () {
    vm.stream.sourceType = LivestreamSourceType.channelServer;

    final json = vm.request().toJson();

    expect(json['source'], {
      'url': 'https://radio.example/stream',
      'channel': 'c1',
      'onDemand': false,
    });
    expect(json['secret'], {'token': 'secret'});
  });

  test('notices unsaved changes of the source, but not of the title', () {
    vm.stream.secret = LivestreamSecret();
    vm.markSaved();
    expect(vm.sourceChanged, isFalse);

    vm.stream.title = 'Other';
    expect(vm.sourceChanged, isFalse);

    vm.stream.source!.url = 'https://other.example/stream';
    expect(vm.sourceChanged, isTrue);

    vm.stream.source!.url = ' https://radio.example/stream ';
    vm.stream.secret = LivestreamSecret(token: 'new');
    expect(vm.sourceChanged, isTrue);
  });

  test('empty credentials keep the stored ones', () {
    vm.stream.secret = LivestreamSecret(token: '');

    expect(vm.request().toJson().containsKey('secret'), isFalse);
  });

  test('warns about credentials over http', () {
    expect(vm.sendsSecretOverHttp, isFalse);

    vm.stream.source!.url = 'http://radio.example/stream';

    expect(vm.sendsSecretOverHttp, isTrue);
  });

  test('shows only the ingest ways, which the server switched on', () {
    vm.capabilities = const LivestreamCapabilities(
      whep: '/w/{id}/whep',
      ingest: LivestreamIngest(
        whip: '/w/{id}/whip',
        icecast: '/livestream/ingest/{id}',
        rtmp: 1935,
      ),
    );

    expect(vm.whipAddress, 'https://mml.example:5050/w/id1/whip');
    expect(vm.icecastAddress, 'https://mml.example:5050/livestream/ingest/id1');
    expect(
      vm.rtmpAddress('pw'),
      'rtmp://mml.example:1935/ingest/id1?user=source&pass=pw',
    );
    expect(vm.srtAddress('pw'), isNull);
  });

  test('a new livestream has no ingest addresses yet', () {
    vm.stream = Livestream(sourceType: LivestreamSourceType.icecastPush);
    vm.capabilities = const LivestreamCapabilities(
      whep: '/w/{id}/whep',
      ingest: LivestreamIngest(whip: '/w', icecast: '/i', rtmp: 1935),
    );

    expect(vm.icecastAddress, isNull);
    expect(vm.rtmpAddress('pw'), isNull);
  });

  test('keeps the stored credentials only for the same type and server', () {
    vm.stream.hasSecret = true;
    vm.markSaved();
    expect(vm.keepsStoredSecret, isTrue);

    vm.stream.source!.url = 'https://RADIO.example:443/other';
    expect(vm.keepsStoredSecret, isTrue);

    vm.stream.source!.url = 'https://radio.example:8443/stream';
    expect(vm.keepsStoredSecret, isFalse);

    vm.stream.source!.url = 'http://radio.example/stream';
    expect(vm.keepsStoredSecret, isFalse);

    vm.stream.source!.url = ' https://radio.example/stream ';
    vm.stream.sourceType = LivestreamSourceType.webRtcPull;
    expect(vm.keepsStoredSecret, isFalse);

    vm.stream.sourceType = LivestreamSourceType.httpPull;
    vm.stream.hasSecret = false;
    expect(vm.keepsStoredSecret, isFalse);
  });

  test('a new livestream keeps no stored credentials', () {
    vm.stream = Livestream(
      sourceType: LivestreamSourceType.httpPull,
      source: LivestreamSource(url: 'https://radio.example/stream'),
      hasSecret: true,
    )..secret = LivestreamSecret();
    vm.markSaved();

    expect(vm.keepsStoredSecret, isFalse);
  });

  test('removes the stored credentials at once', () async {
    final service = _FakeLivestreamService(0);
    vm = LivestreamEditDialogViewModel(service)
      ..stream = (vm.stream..hasSecret = true);
    vm.markSaved();

    await vm.removeSecret();

    expect(service.removedSecrets, ['id1']);
    expect(vm.stream.hasSecret, isFalse);
    expect(vm.keepsStoredSecret, isFalse);
  });

  test('audio only sources can not be a video', () async {
    expect(LivestreamSourceType.values.where((t) => t.isAudioOnly), [
      LivestreamSourceType.localInput,
      LivestreamSourceType.virtualInput,
      LivestreamSourceType.channelServer,
      LivestreamSourceType.icecastPush,
    ]);

    vm.stream.kind = 1;
    await vm.changeType(LivestreamSourceType.channelServer);

    expect(vm.stream.kind, 0);
  });

  test(
    'loads the sources of the sound server for virtual sound cards',
    () async {
      final service = _FakeLivestreamService(0);
      vm = LivestreamEditDialogViewModel(service)..stream = vm.stream;

      await vm.changeType(LivestreamSourceType.localInput);
      expect(vm.devices!.single.device, 'hw:1,0');
      expect(vm.deviceInputs, 4);

      await vm.changeType(LivestreamSourceType.virtualInput);
      expect(vm.devices!.single.device, 'mml.monitor');
      vm.stream.source!.device = 'mml.monitor';
      expect(vm.deviceInputs, 2);

      await vm.changeType(LivestreamSourceType.virtualInput);
      expect(service.deviceRequests, [false, true]);
    },
  );

  test('loads the channels in chunks, when the list is scrolled', () async {
    final service = _FakeLivestreamService(120);
    vm = LivestreamEditDialogViewModel(service)
      ..locales = lookupAppLocalizations(const Locale('en'))
      ..stream = (vm.stream..sourceType = LivestreamSourceType.channelServer);

    await vm.loadChannels();
    expect(vm.channels!.length, 50);
    expect(vm.hasMoreChannels, isTrue);

    await vm.loadMoreChannels();
    await vm.loadMoreChannels();
    await vm.loadMoreChannels();
    expect(vm.channels!.map((c) => c.id), [
      for (var i = 0; i < 120; i++) 'c$i',
    ]);
    expect(vm.hasMoreChannels, isFalse);
    expect(service.requested, [0, 50, 100]);

    await vm.loadChannels();
    expect(vm.channels!.length, 50);

    service.fail = true;
    await vm.loadChannels();
    expect(vm.channels, isEmpty);
    expect(vm.sourceError, 'SOURCE_UNAUTHORIZED');
    expect(vm.loadingChannels, isFalse);

    // An unreachable server is not asked again until the list is opened.
    await vm.loadMoreChannels();
    expect(vm.hasMoreChannels, isFalse);
    expect(service.requested, [0, 50, 100, 0, 0]);
  });

  test('shows the name of the chosen channel instead of its id', () async {
    final service = _FakeLivestreamService(120);
    vm = LivestreamEditDialogViewModel(service)
      ..stream = (vm.stream
        ..sourceType = LivestreamSourceType.channelServer
        ..source!.channel = 'c110');
    expect(vm.channelLabel, 'c110');

    await vm.findChannelName();
    expect(vm.channelLabel, 'Channel 110');
    expect(vm.channelMissing, isFalse);
    expect(service.requested, [0, 50, 100]);

    vm.chooseChannel(const LivestreamChannel(id: 'c3', name: 'Channel 3'));
    expect((vm.stream.source!.channel, vm.channelLabel), ('c3', 'Channel 3'));
  });

  test('tells, when the chosen channel is gone', () async {
    final service = _FakeLivestreamService(60);
    vm = LivestreamEditDialogViewModel(service)
      ..stream = (vm.stream
        ..sourceType = LivestreamSourceType.channelServer
        ..source!.channel = 'gone');

    await vm.findChannelName();
    expect((vm.channelLabel, vm.channelMissing), ('gone', true));

    vm.chooseChannel(const LivestreamChannel(id: 'c1', name: 'Channel 1'));
    expect(vm.channelMissing, isFalse);

    service.fail = true;
    vm.stream.source!.channel = 'other';
    await vm.findChannelName();
    expect((vm.channelLabel, vm.channelMissing), ('other', false));
  });

  test('searches the name only on the first pages', () async {
    final service = _FakeLivestreamService(1 << 30);
    vm = LivestreamEditDialogViewModel(service)
      ..stream = (vm.stream
        ..sourceType = LivestreamSourceType.channelServer
        ..source!.channel = 'far');

    await vm.findChannelName();

    expect(service.requested.length, 20);
    expect((vm.channelLabel, vm.channelMissing), ('far', false));
  });

  test('explains a channel, which is gone or not sending', () {
    vm.locales = lookupAppLocalizations(const Locale('en'));

    expect(
      vm.errorText('UNKNOWN_CHANNEL'),
      vm.locales.livestreamUnknownChannel,
    );
    expect(
      vm.reasonText('CHANNEL_NOT_LIVE'),
      vm.locales.livestreamReasonChannelNotLive,
    );
  });

  test('explains the reason of a failed check with host, status and type', () {
    vm.locales = lookupAppLocalizations(const Locale('en'));

    expect(vm.reasonText('HOST_NOT_FOUND'), contains('“radio.example”'));
    expect(vm.reasonText('HTTP_ERROR', status: 404), contains('404'));
    expect(
      vm.reasonText('UNSUPPORTED_FORMAT', contentType: 'text/html'),
      contains('“text/html”'),
    );
    expect(vm.reasonText('HTTP_ERROR'), isNull);
    expect(vm.reasonText('SOMETHING_NEW'), isNull);
    expect(vm.reasonText(null), isNull);
  });
}

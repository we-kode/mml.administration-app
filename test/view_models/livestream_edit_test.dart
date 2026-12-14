import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/models/livestreams/livestream_capabilities.dart';
import 'package:mml_admin/models/livestreams/livestream_ingest.dart';
import 'package:mml_admin/models/livestreams/livestream_secret.dart';
import 'package:mml_admin/models/livestreams/livestream_source.dart';
import 'package:mml_admin/types/livestream_source_type.dart';
import 'package:mml_admin/view_models/livestreams/edit.dart';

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

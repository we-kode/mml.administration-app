import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/models/livestreams/livestream_capabilities.dart';
import 'package:mml_admin/types/livestreams/livestream_source_type.dart';
import 'package:mml_admin/types/livestreams/livestream_state.dart';

void main() {
  test('reads the settings of an admin with state and diagnostics', () {
    final stream = Livestream.fromJson({
      'recordId': 'id1',
      'title': 'Radio',
      'sourceType': 7,
      'source': {'onDemand': false},
      'hasSecret': false,
      'hasPushSecret': true,
      'enabled': true,
      'kind': 0,
      'migrated': true,
      'state': 6,
      'listeners': 3,
      'fallbackListeners': 1,
      'restarts': 2,
      'lastError': 'boom',
      'groups': [],
    });

    expect(stream.sourceType, LivestreamSourceType.rtspSrtRtmpPush);
    expect(stream.sourceType!.isPush, isTrue);
    expect(stream.state, LivestreamState.sourceLost);
    expect(stream.hasPushSecret, isTrue);
    expect(stream.migrated, isTrue);
    expect((stream.listeners, stream.fallbackListeners), (3, 1));
    expect((stream.restarts, stream.lastError), (2, 'boom'));
  });

  test('a list item sends no source, so changing groups keeps it', () {
    final stream = Livestream.fromJson({
      'recordId': 'id1',
      'title': 'Radio',
      'state': 2,
      'groups': [],
    });

    final json = stream.toJson();

    expect(json.containsKey('sourceType'), isFalse);
    expect(json.containsKey('source'), isFalse);
    expect(json.containsKey('secret'), isFalse);
    expect(json.containsKey('state'), isFalse);
  });

  test('unknown states and source types fall back to safe values', () {
    expect(LivestreamState.fromValue(99), LivestreamState.offline);
    expect(LivestreamSourceType.fromValue(99), LivestreamSourceType.httpPull);
    expect(LivestreamState.standby.isLive, isTrue);
    expect(LivestreamState.connecting.isLive, isFalse);
  });

  test('capabilities of clients have no ingest, those of admins have', () {
    final client = LivestreamCapabilities.fromJson({
      'whep': '/w/{id}/whep',
      'hls': '/h/{id}',
    });
    final admin = LivestreamCapabilities.fromJson({
      'whep': '/w/{id}/whep',
      'hls': '/h/{id}',
      'ingest': {
        'whip': '/w/{id}/whip',
        'icecast': '/i/{id}',
        'rtmp': 1935,
        'srt': null,
      },
    });

    expect(client.ingest, isNull);
    expect((admin.ingest!.rtmp, admin.ingest!.srt), (1935, null));
    expect(
      LivestreamCapabilities.address('mml.example', admin.whep, 'a').toString(),
      'https://mml.example/w/a/whep',
    );
  });
  testWidgets('the context menu starts a stopped and stops a started '
      'livestream for admins, who control livestreams', (tester) async {
    final locales = lookupAppLocalizations(const Locale('en'));
    final permissions = PermissionService.getInstance();
    addTearDown(permissions.clear);
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    List<String> labels(LivestreamState state) => [
      for (var (_, label, _) in Livestream(
        recordId: 'id1',
        state: state,
      ).getItemActions(context))
        label,
    ];

    expect(labels(LivestreamState.stopped), isEmpty);

    permissions.permissions.value = const AdminPermissions(
      permissions: [Permissions.livestreamsControl],
    );
    expect(labels(LivestreamState.stopped), [locales.livestreamStart]);
    expect(labels(LivestreamState.online), [locales.livestreamStop]);
  });
}

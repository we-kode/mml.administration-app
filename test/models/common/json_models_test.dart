import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/federation/sync_result.dart';
import 'package:mml_admin/models/federation/transfer_progress.dart';
import 'package:mml_admin/models/livestreams/audio_device.dart';
import 'package:mml_admin/models/livestreams/livestream_capabilities.dart';
import 'package:mml_admin/models/livestreams/livestream_channel.dart';
import 'package:mml_admin/models/livestreams/livestream_level.dart';
import 'package:mml_admin/models/livestreams/push_credentials.dart';
import 'package:mml_admin/models/settings/storage_usage.dart';
import 'package:mml_admin/models/share/share_link.dart';
import 'package:mml_admin/models/statistics/client_statistics.dart';
import 'package:mml_admin/models/statistics/statistics_livestream_usage.dart';

void main() {
  test('reads the server values', () {
    final statistics = ClientStatistics.fromJson({
      'total': 4,
      'active': 2,
      'activeDays': 7,
      'countedSince': '2026-01-01',
      'days': [
        {'day': '2026-01-02', 'total': 4, 'registered': 1, 'active': 2},
      ],
    });
    expect([statistics.total, statistics.active], [4, 2]);
    expect(statistics.activeDays, 7);
    expect(statistics.countedSince, DateTime(2026));
    expect(statistics.days.single.date, DateTime(2026, 1, 2));
    expect(statistics.registered, 1);

    final capabilities = LivestreamCapabilities.fromJson({
      'whep': '/w',
      'ingest': {'whip': '/i', 'icecast': '/c', 'rtmp': 1935},
    });
    expect(capabilities.ingest?.rtmp, 1935);
    expect(capabilities.ingest?.srt, isNull);

    final progress = TransferProgress.fromJson({
      'instance': 'peer',
      'direction': 1,
      'transferred': 5,
      'size': 10,
    });
    expect(progress.fraction, 0.5);

    final result = SyncResult.fromJson({'queued': 2, 'skipped': 1});
    expect([result.queued, result.skipped], [2, 1]);
    expect(
      AudioDevice.fromJson({
        'device': 'd',
        'name': 'Mic',
        'channels': 2,
      }).channels,
      2,
    );
    expect(
      PushCredentials.fromJson({'username': 'u', 'password': 'p'}).password,
      'p',
    );
    expect(
      LivestreamChannel.fromJson({
        'id': 'c',
        'name': 'Main',
        'live': true,
      }).live,
      isTrue,
    );
    expect(
      ShareLink.fromJson({
        'id': 'l',
        'createdAt': '2026-01-01T00:00:00Z',
        'expiresAt': '2026-01-02T00:00:00Z',
        'singleUse': false,
        'recordCount': 3,
      }).recordCount,
      3,
    );
  });

  test('falls back to the defaults for missing values', () {
    final statistics = ClientStatistics.fromJson({});
    expect([statistics.total, statistics.active], [0, 0]);
    expect(statistics.activeDays, 30);
    expect(statistics.countedSince, isNull);
    expect(statistics.days, isEmpty);

    final usage = StatisticsLivestreamUsage.fromJson({'id': 'l'});
    expect([usage.peakListeners, usage.availability], [0, 0]);

    final storage = StorageUsage.fromJson({});
    expect([storage.name, storage.totalBytes, storage.usedPercent], ['', 0, 0]);

    final progress = TransferProgress.fromJson({});
    expect([progress.instance, progress.size, progress.fraction], ['', 0, 0]);

    final result = SyncResult.fromJson({});
    expect([result.queued, result.skipped], [0, 0]);

    expect(LivestreamLevel.fromJson({}).bands, isEmpty);
    expect(
      LivestreamChannel.fromJson({'id': 'c', 'name': 'Main'}).live,
      isFalse,
    );
  });
}

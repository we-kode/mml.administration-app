import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/settings/storage_status.dart';

void main() {
  Map<String, dynamic> json(double recordsPercent) => {
    'storages': [
      {
        'name': 'Records',
        'totalBytes': 1000,
        'freeBytes': 100,
        'usedBytes': 900,
        'usedPercent': recordsPercent,
      },
      {
        'name': 'Data',
        'totalBytes': 1000,
        'freeBytes': 500,
        'usedBytes': 500,
        'usedPercent': 50,
      },
    ],
    'warningThresholdPercent': 90,
  };

  test('parses the usage of all storages', () {
    var status = StorageStatus.fromJson(json(90));

    expect(status.storages.length, 2);
    expect(status.storages.first.name, 'Records');
    expect(status.storages.first.usedBytes, 900);
    expect(status.storages.first.totalBytes, 1000);
    expect(status.storages.last.usedPercent, 50);
    expect(status.warningThresholdPercent, 90);
  });

  test('reports storages that reached the threshold as full', () {
    expect(StorageStatus.fromJson(json(90)).full.single.name, 'Records');
    expect(StorageStatus.fromJson(json(89.9)).full, isEmpty);
  });

  test('uses the default threshold if the server sends none', () {
    var status = StorageStatus.fromJson({'storages': []});

    expect(status.warningThresholdPercent, StorageStatus.defaultThreshold);
    expect(status.full, isEmpty);
  });
}

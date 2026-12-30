import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/services/upload/processed_files.dart';

void main() {
  late Directory storage;
  late ProcessedFilesService service;

  setUp(() async {
    storage = await Directory.systemTemp.createTemp('mml_processed');
    service = ProcessedFilesService.withFolder(
      () async => Directory('${storage.path}/processed'),
    );
  });

  tearDown(() => storage.delete(recursive: true));

  test('keeps the files of each folder', () async {
    await service.save('/raw/a', {'1.wav': '1|2'});
    await service.save('/raw/b', {'2.wav': '3|4'});

    expect(await service.load('/raw/a'), {'1.wav': '1|2'});
    expect(await service.load('/raw/b'), {'2.wav': '3|4'});
    expect(await service.load('/raw/c'), isEmpty);

    await service.save('/raw/a', {});
    expect(await service.load('/raw/a'), isEmpty);
  });

  test('folders sharing a file do not mix', () async {
    await service.save('/raw/a b', {'1.wav': '1|2'});

    expect(await service.load('/raw/a-b'), isEmpty);
  });

  test('unreadable data count as no files', () async {
    await service.save('/raw/a', {'1.wav': '1|2'});
    var file = Directory(
      '${storage.path}/processed',
    ).listSync().whereType<File>().single;
    file.writeAsStringSync('{"folder"');

    expect(await service.load('/raw/a'), isEmpty);
  });

  test('forgets the oldest folders', () async {
    for (var i = 0; i < ProcessedFilesService.maxFolders + 3; i++) {
      await service.save('/raw/$i', {'1.wav': '1|2'});
    }

    expect(
      Directory('${storage.path}/processed').listSync(),
      hasLength(ProcessedFilesService.maxFolders),
    );
  });
}

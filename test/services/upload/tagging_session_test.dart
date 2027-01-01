import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/upload/tagging_cover.dart';
import 'package:mml_admin/models/upload/tagging_draft.dart';
import 'package:mml_admin/models/upload/upload_tags.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/services/settings/record_settings.dart';
import 'package:mml_admin/services/upload/processed_files.dart';
import 'package:mml_admin/services/upload/tagging_session.dart';
import 'package:mml_admin/services/upload/upload.dart';
import 'package:mml_admin/services/upload/upload_formats.dart';
import 'package:mml_admin/types/upload/tagging_state.dart';

import '../../util/fake_api.dart';

class _FakeRecordService implements RecordService, RecordSettingsService {
  final uploads = <(String, List<String>, UploadTags?)>[];
  int? error;

  @override
  Future upload(
    File file,
    String fileName,
    List<String> groups, {
    UploadTags? tags,
    UploadBackup? backup,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    uploads.add((fileName, groups, tags));
    if (error != null) {
      var options = RequestOptions();
      throw DioException(
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: error),
      );
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory root;
  late _FakeRecordService records;
  late UploadService uploads;
  late UploadFormatsService formats;
  late ProcessedFilesService processed;

  Future<TaggingSession> start({DateTime? date}) async {
    var session = TaggingSession(
      folder: '${root.path}${Platform.pathSeparator}raw',
      groups: ['g1'],
      date: date,
      validation: RecordValidation(),
      uploads: uploads,
      formats: formats,
      processed: processed,
    );
    await session.refresh();
    return session;
  }

  /// Waits for the uploads running in the background.
  Future<void> finish(TaggingSession session) => Future.doWhile(() async {
    await Future<void>.delayed(Duration.zero);
    // Loading waits until the processed files are written.
    await processed.load(session.folder);
    return session.files.any((file) => file.state == TaggingState.uploading);
  });

  setUp(() async {
    root = await Directory.systemTemp.createTemp('mml_tagging');
    for (var name in ['R10.WAV', 'R9.wav', 'notes.txt', 'sub/R11.ogg']) {
      var file = File('${root.path}/raw/$name');
      await file.create(recursive: true);
      await file.writeAsString(name);
    }
    records = _FakeRecordService();
    uploads = UploadService.withDependencies(
      service: records,
      settings: records,
      onFailed: (_) {},
    );
    var api = FakeApi()
      ..answers['/media/upload/formats'] = (200, ['mp3', 'wav', 'ogg']);
    formats = UploadFormatsService.withApi(api);
    await formats.refresh();
    processed = ProcessedFilesService.withFolder(
      () async => Directory('${root.path}/processed'),
    );
  });

  tearDown(() => root.delete(recursive: true));

  test('lists the audio files with numbers sorted by their value', () async {
    var session = await start();

    expect(
      [for (var file in session.files) file.name.replaceAll(r'\', '/')],
      ['R9.wav', 'R10.WAV', 'sub/R11.ogg'],
    );
    expect(session.failed, isFalse);
  });

  test('takes over the values of the last file', () async {
    var session = await start();
    var [first, second, _] = session.files;
    expect(session.draftOf(first).trackNumber, isNull);

    session.toggleKept(RecordValidationKeys.genre);
    await session.save(
      first,
      TaggingDraft(
        trackNumber: 7,
        title: 'Title',
        artist: 'Choir',
        album: 'Album',
        genre: 'Song',
        language: 'Deutsch',
        cover: const TaggingCover.library('c1', 'c1.jpg'),
      ),
    );

    var draft = session.draftOf(second);
    expect(draft.trackNumber, 8);
    expect(draft.genre, 'Song');
    expect(draft.album, 'Album');
    expect(draft.cover!.coverId, 'c1');
    expect(draft.title, isNull);
    expect(draft.artist, isNull);
    expect(draft.language, isNull);
    expect(session.nextOpen(first), second);

    await finish(session);
    var other = await start();
    expect(other.draftOf(other.files.last).trackNumber, isNull);
    expect(other.draftOf(other.files.last).album, isNull);
  });

  test('uploads the saved file with its values', () async {
    var session = await start(date: DateTime(2026, 12, 28));

    await session.save(
      session.files.first,
      TaggingDraft(trackNumber: 1, title: ' ', genre: ' Song '),
    );
    await finish(session);

    var (name, groups, tags) = records.uploads.single;
    expect(name, 'R9.wav');
    expect(groups, ['g1']);
    expect(tags!.toJson(), {
      'title': null,
      'artist': null,
      'album': null,
      'genre': 'Song',
      'language': null,
      'trackNumber': 1,
      'date': '2026-12-28',
      'coverId': null,
    });
    expect(session.done, 1);
  });

  test('remembers uploaded files until they are deleted or changed', () async {
    var session = await start();
    for (var file in session.files) {
      await session.save(file, TaggingDraft(trackNumber: 1));
    }
    await finish(session);

    expect((await start()).done, 3);

    File('${root.path}/raw/R9.wav').deleteSync();
    File('${root.path}/raw/R10.WAV').writeAsStringSync('another recording');
    session = await start();
    expect(session.done, 1);
    expect(await processed.load(session.folder), hasLength(1));
  });

  test(
    'a failed upload keeps its values and does not change the counting',
    () async {
      var session = await start();
      var [first, second, _] = session.files;
      records.error = HttpStatus.internalServerError;
      await session.save(first, TaggingDraft(trackNumber: 1, title: 'Title'));
      await finish(session);
      records.error = null;
      await session.save(second, session.draftOf(second));
      await finish(session);

      expect(first.state, TaggingState.failed);
      expect(session.draftOf(first).title, 'Title');

      await session.save(first, session.draftOf(first));
      await finish(session);
      expect(first.state, TaggingState.done);
      expect(session.draftOf(session.files.last).trackNumber, 3);

      // Values entered for another file bring their new number.
      records.error = HttpStatus.internalServerError;
      await session.save(first, TaggingDraft(trackNumber: 3));
      await finish(session);
      expect(session.draftOf(session.files.last).trackNumber, 4);
    },
  );

  test('processed files can be opened again and stay open', () async {
    var session = await start();
    var file = session.files.first;
    await session.save(file, TaggingDraft(trackNumber: 5, title: 'Title'));
    await finish(session);

    session.reopen([file]);

    expect(file.state, TaggingState.open);
    expect(session.draftOf(file).title, 'Title');
    await finish(session);
    expect((await start()).done, 0);
    await session.save(file, session.draftOf(file));
    await finish(session);
    expect(records.uploads, hasLength(2));
    expect(session.done, 1);
  });

  test('files the library contains already are processed', () async {
    records.error = HttpStatus.conflict;
    var session = await start();

    await session.save(session.files.first, TaggingDraft(trackNumber: 1));
    await finish(session);

    expect(session.files.first.state, TaggingState.done);
  });

  test('files, which are still recorded, are not uploaded', () async {
    var session = await start();
    File(
      session.files.first.path,
    ).writeAsStringSync('more', mode: FileMode.append);

    expect(
      await session.save(session.files.first, TaggingDraft(trackNumber: 1)),
      isFalse,
    );
    expect(records.uploads, isEmpty);

    // The recording is finished.
    expect(
      await session.save(session.files.first, TaggingDraft(trackNumber: 1)),
      isTrue,
    );
    await finish(session);
    expect(records.uploads, hasLength(1));
  });

  test('a missing folder is reported and forgets nothing', () async {
    var session = await start();
    await session.save(session.files.first, TaggingDraft(trackNumber: 1));
    await finish(session);
    Directory(session.folder).renameSync('${root.path}/moved');

    var missing = await start();

    expect(missing.failed, isTrue);
    Directory('${root.path}/moved').renameSync(session.folder);
    expect((await start()).done, 1);
  });

  test('folders with many files are read and remembered', () async {
    var folder = Directory('${root.path}/raw/many')..createSync();
    for (var i = 0; i < _many; i++) {
      File('${folder.path}/$i.wav').createSync();
    }
    var watch = Stopwatch()..start();

    var session = await start();
    for (var file in session.files) {
      file.processed = true;
    }
    await processed.save(session.folder, {
      for (var file in session.files) file.name: file.version,
    });
    session = await start();

    expect(session.done, _many + 3);
    // ignore: avoid_print
    print('$_many files read twice in ${watch.elapsedMilliseconds} ms');
  }, timeout: const Timeout(Duration(minutes: 2)));
}

const int _many = 20000;

import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/upload/upload_defaults.dart';
import 'package:mml_admin/models/upload/upload_item.dart';
import 'package:mml_admin/models/upload/upload_tags.dart';
import 'package:mml_admin/services/records/record.dart';
import 'package:mml_admin/services/settings/record_settings.dart';
import 'package:mml_admin/services/upload/upload.dart';
import 'package:mml_admin/types/upload/upload_errors.dart';
import 'package:mml_admin/types/upload/upload_state.dart';

class _Validation extends RecordValidation {
  final bool valid;

  _Validation(this.valid);

  @override
  Future<bool> isValid(
    String fileName,
    File file, {
    Future<UploadDefaults> Function(
      String? genre,
      String? artist,
      String? album,
    )?
    defaults,
  }) async {
    validationErrors = valid ? [] : [RecordValidationErrors.title];
    return valid;
  }
}

class _FakeRecordService implements RecordService, RecordSettingsService {
  bool valid = true;
  final uploads = <(String, List<String>)>[];
  Completer<void>? block;
  DioException? error;

  @override
  Future<RecordValidation> getValidationSettings() async => _Validation(valid);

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
    uploads.add((fileName, groups));
    if (error != null) {
      throw error!;
    }

    if (block != null) {
      await Future.any([block!.future, cancelToken!.whenCancel]);
      if (cancelToken.isCancelled) {
        throw DioException.requestCancelled(
          requestOptions: RequestOptions(),
          reason: null,
        );
      }
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Waits until [done] returns true.
Future<void> _until(bool Function() done) => Future.doWhile(() async {
  await Future<void>.delayed(Duration.zero);
  return !done();
});

void main() {
  late Directory folder;
  late _FakeRecordService records;
  late List<UploadItem> failed;
  late UploadService service;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('mml_upload_');
    await Directory('${folder.path}/sub').create();
    await File('${folder.path}/a.mp3').writeAsBytes([1]);
    await File('${folder.path}/sub/b.mp3').writeAsBytes([1]);
    await File('${folder.path}/notes.txt').writeAsString('x');
    records = _FakeRecordService();
    failed = [];
    service = UploadService.withDependencies(
      service: records,
      settings: records,
      onFailed: failed.add,
    );
  });

  tearDown(() => folder.delete(recursive: true));

  test(
    'uploads the mp3 files of folders recursively with the groups',
    () async {
      var runs = 0;
      service.uploaded.addListener(() => runs++);

      await service.add([folder.path], ['g1']);

      expect(
        records.uploads.map((u) => u.$1),
        unorderedEquals(['a.mp3', 'b.mp3']),
      );
      expect(records.uploads.every((u) => u.$2.single == 'g1'), isTrue);
      expect(service.items.map((i) => i.state), everyElement(UploadState.done));
      expect(service.running, isFalse);
      expect(runs, 1);
    },
  );

  test('cancel stops the running upload and the waiting files', () async {
    records.block = Completer();
    var upload = service.add([folder.path], []);
    await _until(() => records.uploads.isNotEmpty);

    service.cancel();
    await upload;

    expect(records.uploads, hasLength(1));
    expect(
      service.items.map((i) => i.state),
      everyElement(UploadState.cancelled),
    );
    service.clear();
    expect(service.items, isEmpty);
  });

  test('files with invalid tags are not uploaded', () async {
    records.valid = false;
    var runs = 0;
    service.uploaded.addListener(() => runs++);

    await service.add(['${folder.path}/a.mp3'], []);

    expect(records.uploads, isEmpty);
    expect(service.items.single.state, UploadState.invalid);
    expect(service.items.single.errors, [RecordValidationErrors.title]);
    expect(service.errors, 1);
    expect(runs, 0);
  });

  test('rejected files are reported with the reason', () async {
    records.error = DioException(
      requestOptions: RequestOptions(),
      response: Response(
        requestOptions: RequestOptions(),
        statusCode: HttpStatus.requestEntityTooLarge,
      ),
    );

    await service.add(['${folder.path}/a.mp3'], []);

    expect(service.items.single.state, UploadState.failed);
    expect(service.items.single.errors, [UploadErrors.tooLarge]);
    expect(failed.single.name, 'a.mp3');
  });

  test('adding files while uploading queues them', () async {
    records.block = Completer();
    var first = service.add(['${folder.path}/a.mp3'], []);
    await _until(() => records.uploads.isNotEmpty);
    var second = service.add(['${folder.path}/sub/b.mp3'], []);
    await _until(() => service.items.length == 2);
    expect(records.uploads, hasLength(1));

    records.block!.complete();
    await Future.wait([first, second]);

    expect(records.uploads.map((u) => u.$1), ['a.mp3', 'b.mp3']);
    expect(service.finished, 2);
  });
}

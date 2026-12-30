import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/extensions/common/multipartfile.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/common/secure_storage.dart';
import 'package:mml_admin/types/common/storage_key.dart';

/// Adapter, which refuses the first request as unauthorized.
class _UnauthorizedAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final List<String> bodies = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    bodies.add(
      requestStream == null ? '' : await utf8.decodeStream(requestStream),
    );
    return ResponseBody.fromBytes([1, 2, 3], requests.length == 1 ? 401 : 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('a refused request is repeated with a refreshed token', () {
    late _UnauthorizedAdapter adapter;
    late ApiService service;
    var refreshes = 0;

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      var storage = SecureStorageService.getInstance();
      await storage.set(StorageKey.serverName, 'example.com');
      await storage.set(StorageKey.refreshToken, 'refresh');
      refreshes = 0;
      adapter = _UnauthorizedAdapter();
      service = ApiService.withAdapter(
        adapter,
        refreshToken: () async => refreshes++,
      );
    });

    test('with the same options', () async {
      var response = await service.request<List<int>>(
        'cover',
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: Duration.zero,
          extra: {ApiService.silentKey: true},
        ),
      );

      expect(response.data, [1, 2, 3]);
      expect(refreshes, 1);
      expect(adapter.requests, hasLength(2));
      expect(adapter.requests.last.receiveTimeout, Duration.zero);
      expect(adapter.requests.last.extra[ApiService.silentKey], isTrue);
    });

    test('with the uploaded file', () async {
      var directory = Directory.systemTemp.createTempSync('mml_admin_test');
      addTearDown(() => directory.deleteSync(recursive: true));
      var file = File('${directory.path}/a.txt')..writeAsStringSync('content');
      var progress = 0;

      await service.request<List<int>>(
        'upload',
        data: FormData.fromMap({
          'title': 'song',
          'file': MultipartFileExtended.fromFileSync(file.path),
        }),
        options: Options(method: 'POST', responseType: ResponseType.bytes),
        onSendProgress: (sent, _) => progress = sent,
      );

      expect(adapter.bodies, hasLength(2));
      expect(adapter.bodies.last, contains('content'));
      expect(adapter.bodies.last, contains('song'));
      expect(progress, greaterThan(0));
    });
  });

  test('query parameters without value are left out', () {
    expect(
      ApiService.withoutEmpty({'filter': null, 'skip': null, 'take': 100}),
      {'take': 100},
    );
    expect(ApiService.withoutEmpty(null), isNull);
  });
}

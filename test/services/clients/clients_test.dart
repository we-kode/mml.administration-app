import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/clients/clients.dart';

/// Api, which answers all requests with the [data].
class _Api extends Fake implements ApiService {
  final Map<String, dynamic> data;

  _Api(this.data);

  @override
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: this.data as T,
    );
  }
}

/// Api, which records the requested paths and fails the transfer of the
/// [failingPath] with [transferStatus].
class _TransferApi extends Fake implements ApiService {
  final int? transferStatus;
  final String failingPath;
  final List<String> paths = [];

  _TransferApi([
    this.transferStatus,
    this.failingPath = '/media/favorite/transfer',
  ]);

  @override
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    paths.add(path);
    final requestOptions = RequestOptions(path: path);
    if (path == failingPath && transferStatus != null) {
      throw DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: transferStatus,
        ),
      );
    }

    return Response(requestOptions: requestOptions, statusCode: 200);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('assuming a client', () {
    test(
      'transfers favorites and settings before the old client is deleted',
      () async {
        final api = _TransferApi();

        await ClientService.withApi(api).transferDataAndDelete('old', 'new');

        expect(api.paths, [
          '/media/favorite/transfer',
          '/media/clientSettings/transfer',
          '/identity/client/deleteList',
        ]);
      },
    );

    test('keeps the old client, when only the data is copied', () async {
      final api = _TransferApi();

      await ClientService.withApi(api).transferData('old', 'new');

      expect(api.paths, ClientService.transferPaths);
    });

    for (final path in ClientService.transferPaths) {
      test('keeps the old client, if the transfer $path fails', () async {
        final api = _TransferApi(500, path);

        await expectLater(
          ClientService.withApi(api).transferDataAndDelete('old', 'new'),
          throwsA(isA<DioException>()),
        );

        expect(api.paths, isNot(contains('/identity/client/deleteList')));
      });

      test('skips the transfer $path on servers without it', () async {
        final api = _TransferApi(404, path);

        await ClientService.withApi(api).transferDataAndDelete('old', 'new');

        expect(api.paths.length, 3);
        expect(api.paths.last, '/identity/client/deleteList');
      });
    }
  });

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      StorageKey.serverName.key: 'old.example.com',
    });
  });

  group('connection settings', () {
    test('use the server announced by the server', () async {
      final service = ClientService.withApi(
        _Api({'apiKey': 'key', 'serverName': 'new.example.com'}),
      );

      final settings = await service.getConnectionSettings();

      expect(settings.serverName, 'new.example.com');
      expect(settings.apiKey, 'key');
    });

    test('keep the signature of the server for the QR code', () async {
      final settings = await ClientService.withApi(
        _Api({'apiKey': 'key', 'serverName': null, 'signature': 'signed'}),
      ).getConnectionSettings();

      expect(settings.toJson(), {
        'apiKey': 'key',
        'serverName': 'old.example.com',
        'signature': 'signed',
      });
    });

    test('use the server of the admin app without announcement', () async {
      final service = ClientService.withApi(
        _Api({'apiKey': 'key', 'serverName': null}),
      );

      final settings = await service.getConnectionSettings();

      expect(settings.serverName, 'old.example.com');
    });
  });
}

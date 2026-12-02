import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/services/api.dart';
import 'package:mml_admin/services/clients.dart';
import 'package:mml_admin/services/secure_storage.dart';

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

/// Api, which records the requested paths and fails the transfer with [transferStatus].
class _TransferApi extends Fake implements ApiService {
  final int? transferStatus;
  final List<String> paths = [];

  _TransferApi([this.transferStatus]);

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
    if (path == '/media/favorite/transfer' && transferStatus != null) {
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
    test('transfers the favorites before the old client is deleted', () async {
      final api = _TransferApi();

      await ClientService.withApi(api).transferFavoritesAndDelete('old', 'new');

      expect(api.paths, [
        '/media/favorite/transfer',
        '/identity/client/deleteList',
      ]);
    });

    test('keeps the old client, if the transfer fails', () async {
      final api = _TransferApi(500);

      await expectLater(
        ClientService.withApi(api).transferFavoritesAndDelete('old', 'new'),
        throwsA(isA<DioException>()),
      );

      expect(api.paths, ['/media/favorite/transfer']);
    });

    test('deletes the old client on servers without favorites', () async {
      final api = _TransferApi(404);

      await ClientService.withApi(api).transferFavoritesAndDelete('old', 'new');

      expect(api.paths.last, '/identity/client/deleteList');
    });
  });

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      SecureStorageService.serverNameStorageKey: 'old.example.com',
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

    test('use the server of the admin app without announcement', () async {
      final service = ClientService.withApi(
        _Api({'apiKey': 'key', 'serverName': null}),
      );

      final settings = await service.getConnectionSettings();

      expect(settings.serverName, 'old.example.com');
    });
  });
}

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/models/share/share_options.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/common/secure_storage.dart';
import 'package:mml_admin/services/share/share.dart';

/// Api, which answers the settings of share links with the [status].
class _Api extends Fake implements ApiService {
  final int status;

  _Api(this.status);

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
    final requestOptions = RequestOptions(path: path);
    if (status == 200) {
      return Response(
        requestOptions: requestOptions,
        statusCode: status,
        data: <String, dynamic>{} as T,
      );
    }

    throw DioException(
      requestOptions: requestOptions,
      response: Response(requestOptions: requestOptions, statusCode: status),
    );
  }
}

/// Api, which remembers the data of the last request.
class _RecordingApi extends Fake implements ApiService {
  dynamic data;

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
    this.data = data;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: <String, dynamic>{'token': 't', 'shared': 1, 'skipped': 0} as T,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('servers answering with not found do not support sharing', () async {
    expect(await ShareService.withApi(_Api(404)).isSupported(), isFalse);
  });

  test('other errors do not hide sharing', () async {
    expect(await ShareService.withApi(_Api(500)).isSupported(), isTrue);
  });

  test('servers with share settings support sharing', () async {
    expect(await ShareService.withApi(_Api(200)).isSupported(), isTrue);
  });

  group('options', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test('allow listening is preselected and sent on create', () async {
      var api = _RecordingApi();

      await ShareService.withApi(
        api,
      ).create(recordIds: ['r1'], folders: [], options: ShareOptions());

      expect(api.data['allowListening'], isTrue);
      expect(api.data['singleUse'], isTrue);
    });

    test('disabled listening is sent on create', () async {
      var api = _RecordingApi();

      await ShareService.withApi(api).create(
        recordIds: ['r1'],
        folders: [],
        options: ShareOptions(allowListening: false),
      );

      expect(api.data['allowListening'], isFalse);
    });

    test('defaults allow listening until it was saved as disabled', () async {
      var service = ShareService.withApi(_RecordingApi());

      expect((await service.loadDefaults()).allowListening, isTrue);

      await service.saveDefaults(ShareOptions(allowListening: false), false);

      expect(
        await SecureStorageService.getInstance().get(
          StorageKey.shareAllowListening,
        ),
        'false',
      );
      expect((await service.loadDefaults()).allowListening, isFalse);
    });

    test('defaults saved before allow listening disable it', () async {
      FlutterSecureStorage.setMockInitialValues({
        StorageKey.shareValidForHours.key: '24',
        StorageKey.shareSingleUse.key: 'false',
      });

      var options = await ShareService.withApi(_RecordingApi()).loadDefaults();

      expect(options.allowListening, isFalse);
      expect(options.validForHours, 24);
      expect(options.singleUse, isFalse);
    });
  });
}

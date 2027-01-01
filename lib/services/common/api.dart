import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:mml_admin/services/account/auth.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/extensions/common/multipartfile.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/common/secure_storage.dart';

/// Service that handles requests to the server by adding all necessary headers
/// and handles errors with interceptors, that can occur during requests.
class ApiService {
  /// Instance of the api service.
  static final ApiService _instance = ApiService._();

  /// [Dio] instance that is used to send request.
  final Dio _dio = Dio();

  /// Instance of the messenger service, to show messages with.
  final MessengerService _messenger = MessengerService.getInstance();

  /// Instance of the [SecureStorageService] to handle data in the secure
  /// storage.
  final SecureStorageService _store = SecureStorageService.getInstance();

  final Future<void> Function() _refreshToken;

  /// Private constructor of the service.
  ApiService._()
    : _refreshToken = (() => AuthService.getInstance().refreshToken()) {
    initDio(_dio, true);
  }

  /// Creates a service, that sends its requests with the [adapter] and
  /// refreshes the access token with [refreshToken].
  @visibleForTesting
  ApiService.withAdapter(
    HttpClientAdapter adapter, {
    required Future<void> Function() refreshToken,
  }) : _refreshToken = refreshToken {
    initDio(_dio, true);
    _dio.httpClientAdapter = adapter;
  }

  /// Key of [Options.extra], which marks a request, whose server errors the
  /// caller shows itself, so no message is shown for them.
  static const String silentKey = 'silent';

  /// Returns the singleton instance of the [ApiService].
  static ApiService getInstance() {
    return _instance;
  }

  /// Sends a request with the given parameters to the server. Query
  /// parameters without value are left out, so the server uses its defaults.
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return _dio.request<T>(
      path,
      data: data,
      queryParameters: withoutEmpty(queryParameters),
      cancelToken: cancelToken,
      options: options,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  /// Creates the [ModelList] of a page in the [data] of a response, which
  /// holds the `items` from the [offset] on and the `totalCount`.
  static ModelList toModelList(
    dynamic data,
    ModelBase Function(Map<String, dynamic> json) fromJson, {
    int? offset,
  }) => ModelList(
    [for (var item in data['items']) fromJson(item)],
    offset ?? 0,
    data['totalCount'],
  );

  /// Returns the [queryParameters] without those, which have no value. Dio
  /// sends them as name without value, which the server rejects for numbers.
  @visibleForTesting
  static Map<String, dynamic>? withoutEmpty(
    Map<String, dynamic>? queryParameters,
  ) => queryParameters == null
      ? null
      : {
          for (var entry in queryParameters.entries)
            if (entry.value != null) entry.key: entry.value,
        };

  /// Initializes the [dio] instance with interceptors for the default handling.
  ///
  /// Adds interceptors for error handling if [addErrorHandling] is set to true.
  void initDio(Dio dio, bool addErrorHandling) {
    _addRequestOptionsInterceptor(dio);

    if (addErrorHandling) {
      _addDefaultErrorHandlerInterceptor(dio);
    }
  }

  /// Adds an interceptor to the [dio] instance, that adds all necessary headers
  /// to a request send with the passed instance.
  void _addRequestOptionsInterceptor(Dio dio) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          var serverName = await _store.get(StorageKey.serverName);

          options.baseUrl = 'https://$serverName/api/v1.0/';
          options.headers['Accept-Language'] =
              AppearanceService.getInstance().language.locale?.languageCode ??
              Intl.shortLocale(Platform.localeName);

          var accessToken = await _store.get(StorageKey.accessToken);

          if (accessToken != null) {
            options.headers['Authorization'] = "Bearer $accessToken";
          }

          var appKey = await _store.get(StorageKey.appKey);

          if (appKey != null) {
            options.headers['App-Key'] = appKey;
          }

          return handler.next(options);
        },
      ),
    );
  }

  /// Adds an interceptor to the [dio] instance, that handles errors occured
  /// during requests send with the passed instance.
  void _addDefaultErrorHandlerInterceptor(Dio dio) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, handler) async {
          if (e.type == DioExceptionType.cancel) {
            return handler.reject(e);
          }

          if (e.response != null) {
            var statusCode = e.response!.statusCode;
            if (statusCode == HttpStatus.unauthorized) {
              RequestOptions requestOptions = e.requestOptions;

              if (await _store.has(StorageKey.refreshToken)) {
                await _refreshToken();

                if (!(await _store.has(StorageKey.refreshToken))) {
                  // Logout was called, since token incorrect or expired!
                  return handler.reject(e);
                }

                // Retry the same request with the new token. Form data can
                // be sent only once.
                if (requestOptions.data is FormData) {
                  requestOptions.data = _reinitFormData(requestOptions.data);
                }

                try {
                  return handler.resolve(await dio.fetch(requestOptions));
                } on DioException catch (retryError) {
                  return handler.reject(retryError);
                }
              }

              // Unauthorized on login page, must be handled extra!
              _messenger.showMessage(_messenger.incorrectCredentials);
              return handler.reject(e);
            } else if (statusCode == HttpStatus.tooManyRequests &&
                e.requestOptions.path.endsWith('/connect/token')) {
              _messenger.showMessage(_messenger.tooManyLogins);
              return handler.reject(e);
            } else if (statusCode == HttpStatus.forbidden) {
              // The specific widget explains these reasons.
              if (!const [
                'SUPERADMIN_REQUIRED',
                'MORE_PERMISSIONS',
                'MISSING_PERMISSIONS',
              ].contains(e.response!.data)) {
                _messenger.showMessage(_messenger.forbidden);
              }
              // The permissions may have been revoked, so the app hides the
              // functions the admin may not use anymore.
              PermissionService.getInstance().load();
              return handler.reject(e);
            } else if (statusCode != null &&
                statusCode >= HttpStatus.badRequest &&
                statusCode < HttpStatus.internalServerError) {
              // Client errors should be handled by the specific widget!
              return handler.reject(e);
            }
          }

          // All other errors except certificate errors!
          if (e.type is! HandshakeException &&
              e.requestOptions.extra[silentKey] != true) {
            _messenger.showMessage(_messenger.unexpectedError(e.message ?? ""));
          }

          return handler.reject(e);
        },
      ),
    );
  }

  /// Reinitialize the form data when token was refreshed.
  FormData _reinitFormData(dynamic data) {
    FormData formData = FormData();
    formData.fields.addAll(data.fields);
    for (MapEntry mapFile in data.files) {
      formData.files.add(
        MapEntry(
          mapFile.key,
          MultipartFileExtended.fromFileSync(
            mapFile.value.filePath,
            filename: mapFile.value.filename,
          ),
        ),
      );
    }
    return formData;
  }
}

/// Requests with the HTTP method in their name, which all go through
/// [ApiService.request].
extension ApiServiceRequests on ApiService {
  /// Sends a GET request, see [request].
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onReceiveProgress,
  }) => request<T>(
    path,
    queryParameters: queryParameters,
    cancelToken: cancelToken,
    options: _method('GET', options),
    onReceiveProgress: onReceiveProgress,
  );

  /// Sends a POST request with the [data], see [request].
  Future<Response<T>> post<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
  }) => request<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    cancelToken: cancelToken,
    options: _method('POST', options),
    onSendProgress: onSendProgress,
  );

  /// Sends a PUT request with the [data], see [request].
  Future<Response<T>> put<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => request<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    options: _method('PUT', options),
  );

  /// Sends a DELETE request, see [request].
  Future<Response<T>> delete<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => request<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    options: _method('DELETE', options),
  );

  /// Loads one page of a list from the [path]: at most [take] items, which
  /// match the [filter], starting at [offset], and creates each item with
  /// [fromJson]. Further [queryParameters] are added. Lists, which are
  /// filtered with a body, send it as [data] with a POST request.
  Future<ModelList> page(
    String path,
    ModelBase Function(Map<String, dynamic> json) fromJson, {
    String? filter,
    int? offset,
    int? take,
    Map<String, dynamic>? queryParameters,
    data,
    String method = 'GET',
    String? contentType,
  }) async {
    var response = await request(
      path,
      data: data,
      queryParameters: {
        'filter': filter,
        'skip': offset,
        'take': take,
        ...?queryParameters,
      },
      options: Options(method: method, contentType: contentType),
    );
    return ApiService.toModelList(response.data, fromJson, offset: offset);
  }

  static Options _method(String method, Options? options) =>
      (options ?? Options()).copyWith(method: method);
}

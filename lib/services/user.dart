import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/models/session.dart';
import 'package:mml_admin/models/user.dart';
import 'package:mml_admin/services/api.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/secure_storage.dart';
import 'package:mml_admin/view_models/login.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Service that handles the admin user data of the server.
class UserService {
  /// Instance of the user service.
  static final UserService _instance = UserService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Instance of the [SecureStorageService] to handle data in the secure
  /// storage.
  final SecureStorageService _storage = SecureStorageService.getInstance();

  /// Instance of the messenger service, to show messages with.
  final MessengerService _messenger = MessengerService.getInstance();

  /// The running refresh of the tokens or null.
  Future<void>? _refresh;

  /// Private constructor of the service.
  UserService._();

  /// Returns the singleton instance of the [UserService].
  static UserService getInstance() {
    return _instance;
  }

  /// Returns a list of users with the amount of [take] that match the given
  /// [filter] starting from the [offset].
  Future<ModelList> getUsers(String? filter, int? offset, int? take) async {
    var response = await _apiService.request(
      '/identity/user/list',
      queryParameters: {'filter': filter, 'skip': offset, 'take': take},
      options: Options(method: 'GET'),
    );

    return ModelList(
      List<User>.from(
        response.data['items'].map((item) => User.fromJson(item)),
      ),
      offset ?? 0,
      response.data['totalCount'],
    );
  }

  /// Loads the user with the given [id] from the server.
  ///
  /// Returns the [User] instance or null if the user was not found.
  Future<User> getUser(int id) async {
    var response = await _apiService.request(
      '/identity/user/$id',
      options: Options(method: 'GET'),
    );

    return User.fromJson(response.data);
  }

  /// Deletes the users with the given [userIds] on the server.
  Future<void> deleteUsers(List<int> userIds) async {
    await _apiService.request(
      '/identity/user/deleteList',
      data: userIds,
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
  }

  /// Creates the given [User] on the server.
  Future<void> createUser(User user) async {
    await _apiService.request(
      '/identity/user/create',
      data: user.toJson(),
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
  }

  /// Updates the given [User] on the server.
  Future<void> updateUser(User user) async {
    // Sent null for empty password to prevent change!
    user.password = (user.password ?? '').isNotEmpty ? user.password : null;

    await _apiService.request(
      '/identity/user${user.id == null ? '' : '/${user.id}'}',
      data: user.toJson(),
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
  }

  /// Returns the description of this device and app sent with the login, e.g.
  /// `Windows 11 Pro 10.0 (Build 26300) (windows) · 4.1.0`. It contains the
  /// operating system, the app version and the storage namespace, but no
  /// name of the device.
  static Future<String> deviceInfo() async {
    var version = (await PackageInfo.fromPlatform()).version;
    var namespace = SecureStorageService.namespace;
    return '${Platform.operatingSystemVersion.replaceAll('"', '')} '
        '(${Platform.operatingSystem}) · $version'
        '${namespace.isEmpty ? '' : ' · $namespace'}';
  }

  /// Tries to login with the given [username] and [password].
  ///
  /// If the login is successfully the returned tokens gets persisted to the
  /// secure storage.
  Future login(String username, String password) async {
    var clientId = await _storage.get(SecureStorageService.clientIdStorageKey);

    Response<Map> response = await _apiService.request(
      '/identity/connect/token',
      data: <String, dynamic>{
        'grant_type': 'password',
        'client_id': clientId,
        'scope': 'offline_access',
        'username': username,
        'password': password,
        'device_info': await deviceInfo(),
      },
      options: Options(
        method: 'POST',
        contentType: Headers.formUrlEncodedContentType,
      ),
    );

    if (response.statusCode == HttpStatus.ok) {
      await _storeTokens(response.data);
    }
  }

  /// Logs the current user out, deletes the tokens from the secure storage
  /// and redirects the user to the login page.
  Future logout() async {
    try {
      // Use new dio instance without error handling to avoid endless logout
      // loop.
      var dio = Dio();
      _apiService.initDio(dio, false);

      await dio.request(
        '/identity/connect/logout',
        data: <String, dynamic>{},
        options: Options(
          method: 'POST',
          contentType: Headers.formUrlEncodedContentType,
        ),
      );
    } catch (e) {
      // Ignore all errors, since logout will always be done by expiration of
      // tokens.
    } finally {
      // Delete the tokens from the storage.
      await _storage.delete(SecureStorageService.accessTokenStorageKey);
      await _storage.delete(SecureStorageService.accessTokenExpiresStorageKey);
      await _storage.delete(SecureStorageService.refreshTokenStorageKey);

      // Redirect the user to the login screen.
      NavigatorState state =
          RouterService.getInstance().navigatorKey.currentState!;
      state.pushReplacementNamed(LoginViewModel.route);
    }
  }

  /// Returns the active login sessions of the current admin.
  Future<List<Session>> getSessions() async {
    var response = await _apiService.request(
      '/identity/user/sessions',
      options: Options(method: 'GET'),
    );

    return List<Session>.from(
      (response.data as List).map((e) => Session.fromJson(e)),
    );
  }

  /// Ends the login session with the given [id] on the server.
  Future<void> endSession(String id) async {
    await _apiService.request(
      '/identity/user/sessions/${Uri.encodeComponent(id)}',
      options: Options(method: 'DELETE'),
    );
  }

  /// Ends all login sessions of the current admin on the server.
  Future<void> endAllSessions() async {
    await _apiService.request(
      '/identity/user/sessions/revokeAll',
      options: Options(method: 'POST'),
    );
  }

  /// Returns the current logged in [User] or null.
  Future<User?> getUserInfo() async {
    if (await _storage.has(SecureStorageService.accessTokenStorageKey)) {
      var response = await _apiService.request(
        '/identity/connect/userinfo',
        options: Options(method: 'GET'),
      );
      var user = User.fromJson(response.data);
      return user;
    }

    return null;
  }

  /// Returns the stored access token. It is refreshed before, if it expires
  /// within [margin] or its expiry is unknown, e.g. for sockets, which the
  /// server rejects with an expired token.
  Future<String?> validAccessToken({
    Duration margin = const Duration(seconds: 30),
  }) async {
    var expires = DateTime.tryParse(
      await _storage.get(SecureStorageService.accessTokenExpiresStorageKey) ??
          '',
    );
    if (expires == null || DateTime.now().add(margin).isAfter(expires)) {
      await refreshToken();
    }

    return _storage.get(SecureStorageService.accessTokenStorageKey);
  }

  Future<void> _storeTokens(dynamic data) async {
    await _storage.set(
      SecureStorageService.accessTokenStorageKey,
      data?['access_token'],
    );
    await _storage.set(
      SecureStorageService.refreshTokenStorageKey,
      data?['refresh_token'],
    );
    var seconds = (data?['expires_in'] as num?)?.toInt();
    if (seconds == null) {
      await _storage.delete(SecureStorageService.accessTokenExpiresStorageKey);
    } else {
      await _storage.set(
        SecureStorageService.accessTokenExpiresStorageKey,
        DateTime.now().add(Duration(seconds: seconds)).toIso8601String(),
      );
    }
  }

  /// Tries to refresh the tokens with the credentials stored in the secure
  /// storage. Concurrent calls wait for the same refresh.
  Future<void> refreshToken() {
    return _refresh ??= _refreshToken().whenComplete(() => _refresh = null);
  }

  // A refresh token can only be redeemed once and the secure storage must not
  // be written concurrently, so only one refresh runs at a time.
  Future<void> _refreshToken() async {
    var dio = Dio();
    _apiService.initDio(dio, false);

    try {
      // Get new tokens.
      var clientId = await _storage.get(
        SecureStorageService.clientIdStorageKey,
      );
      var refreshToken = await _storage.get(
        SecureStorageService.refreshTokenStorageKey,
      );

      Response response = await dio.request(
        "/identity/connect/token",
        data: <String, dynamic>{
          "grant_type": "refresh_token",
          "client_id": clientId,
          "refresh_token": refreshToken,
          "scope": "offline_access",
        },
        options: Options(
          method: 'POST',
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      // Store the tokens on successfull request.
      if (response.statusCode == HttpStatus.ok) {
        await _storeTokens(response.data);
        PermissionService.getInstance().load();
      } else {
        _messenger.showMessage(_messenger.relogin);
        await logout();
      }
    } catch (e) {
      // Logout on errors.
      _messenger.showMessage(_messenger.relogin);
      await logout();
    }
  }
}

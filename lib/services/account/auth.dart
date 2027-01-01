import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/account/session.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/services/common/secure_storage.dart';
import 'package:mml_admin/view_models/account/login.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Service that logs the admin in and out, keeps the tokens valid and
/// handles the login sessions of the admin.
class AuthService {
  /// Instance of the auth service.
  static final AuthService _instance = AuthService._();

  final ApiService _apiService = ApiService.getInstance();
  final SecureStorageService _storage = SecureStorageService.getInstance();
  final MessengerService _messenger = MessengerService.getInstance();

  /// The running refresh of the tokens or null.
  Future<void>? _refresh;

  AuthService._();

  /// Returns the singleton instance of the [AuthService].
  static AuthService getInstance() {
    return _instance;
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
    var clientId = await _storage.get(StorageKey.clientId);

    Response<Map> response = await _apiService.post(
      '/identity/connect/token',
      data: <String, dynamic>{
        'grant_type': 'password',
        'client_id': clientId,
        'scope': 'offline_access',
        'username': username,
        'password': password,
        'device_info': await deviceInfo(),
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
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
      await _storage.delete(StorageKey.accessToken);
      await _storage.delete(StorageKey.accessTokenExpires);
      await _storage.delete(StorageKey.refreshToken);

      // Redirect the user to the login screen.
      NavigatorState state =
          RouterService.getInstance().navigatorKey.currentState!;
      state.pushReplacementNamed(LoginViewModel.route);
    }
  }

  /// Returns the active login sessions of the current admin.
  Future<List<Session>> getSessions() async {
    var response = await _apiService.get('/identity/user/sessions');

    return List<Session>.from(
      (response.data as List).map((e) => Session.fromJson(e)),
    );
  }

  /// Ends the login session with the given [id] on the server.
  Future<void> endSession(String id) async {
    await _apiService.delete(
      '/identity/user/sessions/${Uri.encodeComponent(id)}',
    );
  }

  /// Ends all login sessions of the current admin on the server.
  Future<void> endAllSessions() async {
    await _apiService.post('/identity/user/sessions/revokeAll');
  }

  /// Returns the current logged in [User] or null.
  Future<User?> getUserInfo() async {
    if (await _storage.has(StorageKey.accessToken)) {
      var response = await _apiService.get('/identity/connect/userinfo');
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
      await _storage.get(StorageKey.accessTokenExpires) ?? '',
    );
    if (expires == null || DateTime.now().add(margin).isAfter(expires)) {
      await refreshToken();
    }

    return _storage.get(StorageKey.accessToken);
  }

  Future<void> _storeTokens(dynamic data) async {
    await _storage.set(StorageKey.accessToken, data?['access_token']);
    await _storage.set(StorageKey.refreshToken, data?['refresh_token']);
    var seconds = (data?['expires_in'] as num?)?.toInt();
    if (seconds == null) {
      await _storage.delete(StorageKey.accessTokenExpires);
    } else {
      await _storage.set(
        StorageKey.accessTokenExpires,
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
      var clientId = await _storage.get(StorageKey.clientId);
      var refreshToken = await _storage.get(StorageKey.refreshToken);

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

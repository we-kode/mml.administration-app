import 'package:dio/dio.dart';

import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/roles/admin_permissions.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';

/// Service that provides the permissions of the signed in admin. The server
/// checks every request; the app only hides what the admin may not use.
class PermissionService {
  /// Instance of the permission service.
  static final PermissionService _instance = PermissionService._(
    ApiService.getInstance().request,
  );

  final Future<Response<dynamic>> Function(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  })
  _request;

  /// The current permissions of the signed in admin.
  final ValueNotifier<AdminPermissions> permissions = ValueNotifier(
    const AdminPermissions(),
  );

  /// The running load of the permissions or null.
  Future<void>? _loading;

  /// Private constructor of the service.
  PermissionService._(this._request);

  /// Creates a service, which sends its requests with [request].
  @visibleForTesting
  PermissionService.test(this._request);

  /// Returns the singleton instance of the [PermissionService].
  static PermissionService getInstance() {
    return _instance;
  }

  /// Whether the signed in admin has at least one of the permissions in
  /// [anyOf].
  bool can(List<String> anyOf) => permissions.value.can(anyOf);

  /// Whether the signed in admin has the superadmin role.
  bool get isSuperadmin => permissions.value.isSuperadmin;

  /// Whether the server supports roles.
  bool get rolesSupported =>
      !identical(permissions.value, AdminPermissions.all);

  /// Loads the current permissions. Servers without roles grant every
  /// permission. The known permissions are kept on other errors.
  /// Concurrent calls wait for the same load.
  Future<void> load() {
    return _loading ??= _load().whenComplete(() => _loading = null);
  }

  /// Removes the permissions, e.g. after the logout.
  void clear() {
    permissions.value = const AdminPermissions();
  }

  Future<void> _load() async {
    try {
      var response = await _request(
        '/identity/user/permissions',
        options: Options(method: 'GET'),
      );
      permissions.value = AdminPermissions.fromJson(response.data);
    } on DioException catch (e) {
      if (e.isNotFound) {
        permissions.value = AdminPermissions.all;
      }
    }
  }
}

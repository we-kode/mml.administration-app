import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/models/role.dart';
import 'package:mml_admin/services/api.dart';

/// Service that handles the admin roles of the server.
class RoleService {
  /// Instance of the role service.
  static final RoleService _instance = RoleService._(
    ApiService.getInstance().request,
  );

  final Future<Response<dynamic>> Function(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  })
  _request;

  /// Private constructor of the service.
  RoleService._(this._request);

  /// Creates a service, which sends its requests with [request].
  @visibleForTesting
  RoleService.test(this._request);

  /// Returns the singleton instance of the [RoleService].
  static RoleService getInstance() {
    return _instance;
  }

  /// Returns a list of roles with the amount of [take] that match the given
  /// [filter] starting from the [offset]. The superadmin role is first.
  Future<ModelList> getRoles(String? filter, int? offset, int? take) async {
    var response = await _request(
      '/identity/role',
      queryParameters: {'filter': filter, 'skip': offset, 'take': take},
      options: Options(method: 'GET'),
    );

    return ModelList(
      List<Role>.from(
        response.data['items'].map((item) => Role.fromJson(item)),
      ),
      offset ?? 0,
      response.data['totalCount'],
    );
  }

  /// Loads the role with the given [id].
  Future<Role> getRole(int id) async {
    var response = await _request(
      '/identity/role/$id',
      options: Options(method: 'GET'),
    );

    return Role.fromJson(response.data);
  }

  /// Loads all permissions that can be granted, in display order, each with
  /// the permissions it requires.
  Future<Map<String, List<String>>> getCatalog() async {
    var response = await _request(
      '/identity/role/catalog',
      options: Options(method: 'GET'),
    );

    return {
      for (var permission in response.data as List)
        permission['key'] as String: List<String>.from(permission['requires']),
    };
  }

  /// Creates the given [role] or updates it, if it has an id.
  Future<void> saveRole(Role role) async {
    await _request(
      '/identity/role${role.id == null ? '' : '/${role.id}'}',
      data: {'name': role.name, 'permissions': role.permissions},
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
  }

  /// Deletes the roles with the given [ids].
  Future<void> deleteRoles(List<int> ids) async {
    await _request(
      '/identity/role/deleteList',
      data: ids,
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
  }
}

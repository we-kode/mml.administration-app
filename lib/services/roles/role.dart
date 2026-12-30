import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/roles/role.dart';
import 'package:mml_admin/services/common/api.dart';

/// Service that handles the admin roles of the server.
class RoleService {
  /// Instance of the role service.
  static final RoleService _instance = RoleService._(ApiService.getInstance());

  final ApiService _api;

  /// Private constructor of the service.
  RoleService._(this._api);

  /// Creates a service, which sends its requests with the [api].
  @visibleForTesting
  RoleService.test(this._api);

  /// Returns the singleton instance of the [RoleService].
  static RoleService getInstance() {
    return _instance;
  }

  /// Returns a list of roles with the amount of [take] that match the given
  /// [filter] starting from the [offset]. The superadmin role is first.
  Future<ModelList> getRoles(String? filter, int? offset, int? take) =>
      _api.page(
        '/identity/role',
        Role.fromJson,
        filter: filter,
        offset: offset,
        take: take,
      );

  /// Loads the role with the given [id].
  Future<Role> getRole(int id) async {
    var response = await _api.get('/identity/role/$id');

    return Role.fromJson(response.data);
  }

  /// Loads all permissions that can be granted, in display order, each with
  /// the permissions it requires.
  Future<Map<String, List<String>>> getCatalog() async {
    var response = await _api.get('/identity/role/catalog');

    return {
      for (var permission in response.data as List)
        permission['key'] as String: List<String>.from(permission['requires']),
    };
  }

  /// Creates the given [role] or updates it, if it has an id.
  Future<void> saveRole(Role role) async {
    await _api.post(
      '/identity/role${role.id == null ? '' : '/${role.id}'}',
      data: {'name': role.name, 'permissions': role.permissions},
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Deletes the roles with the given [ids].
  Future<void> deleteRoles(List<int> ids) async {
    await _api.post(
      '/identity/role/deleteList',
      data: ids,
      options: Options(contentType: Headers.jsonContentType),
    );
  }
}

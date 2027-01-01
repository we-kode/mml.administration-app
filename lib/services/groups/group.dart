import 'package:dio/dio.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/services/common/api.dart';

/// Service that handles the groups data of the server.
class GroupService {
  /// Instance of the group service.
  static final GroupService _instance = GroupService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Private constructor of the service.
  GroupService._();

  /// Returns the singleton instance of the [GroupService].
  static GroupService getInstance() {
    return _instance;
  }

  /// Returns a list of groups with the amount of [take] that match the given
  /// [filter] starting from the [offset].
  Future<ModelList> getGroups(String? filter, int? offset, int? take) async {
    return _apiService.page(
      '/identity/group',
      Group.fromJson,
      filter: filter,
      offset: offset,
      take: take,
    );
  }

  /// Returns a list of groups in the media service with the amount of [take]
  /// that match the given [filter] starting from the [offset].
  Future<ModelList> getMediaGroups(
    String? filter,
    int? offset,
    int? take,
  ) async {
    return _apiService.page(
      '/media/group',
      Group.fromJson,
      filter: filter,
      offset: offset,
      take: take,
    );
  }

  /// Deletes the groups with the given [groupIds] on the server.
  Future<void> deleteGroups(List<String> groupIds) async {
    await _apiService.post(
      '/identity/group/deleteList',
      data: groupIds,
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Updates the given [Group] on the server.
  Future<void> updateGroup(Group group) async {
    await _apiService.post('/identity/group/${group.id}', data: group.toJson());
  }

  /// Creates the given [Group] on the server.
  Future<void> createGroup(Group group) async {
    await _apiService.post('/identity/group', data: group.toJson());
  }

  /// Loads the group with the given [id] from the server.
  Future<Group> getGroup(String id) async {
    var response = await _apiService.get('/identity/group/$id');

    return Group.fromJson(response.data);
  }
}

import 'package:dio/dio.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/services/common/api.dart';

/// Service that handles the admins on the server.
class UserService {
  /// Instance of the user service.
  static final UserService _instance = UserService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Private constructor of the service.
  UserService._();

  /// Returns the singleton instance of the [UserService].
  static UserService getInstance() {
    return _instance;
  }

  /// Returns a list of users with the amount of [take] that match the given
  /// [filter] starting from the [offset].
  Future<ModelList> getUsers(String? filter, int? offset, int? take) async {
    return _apiService.page(
      '/identity/user/list',
      User.fromJson,
      filter: filter,
      offset: offset,
      take: take,
    );
  }

  /// Loads the user with the given [id] from the server.
  ///
  /// Returns the [User] instance or null if the user was not found.
  Future<User> getUser(int id) async {
    var response = await _apiService.get('/identity/user/$id');

    return User.fromJson(response.data);
  }

  /// Deletes the users with the given [userIds] on the server.
  Future<void> deleteUsers(List<int> userIds) async {
    await _apiService.post(
      '/identity/user/deleteList',
      data: userIds,
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Creates the given [User] on the server.
  Future<void> createUser(User user) async {
    await _apiService.post(
      '/identity/user/create',
      data: user.toJson(),
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Updates the given [User] on the server.
  Future<void> updateUser(User user) async {
    // Sent null for empty password to prevent change!
    user.password = (user.password ?? '').isNotEmpty ? user.password : null;

    await _apiService.post(
      '/identity/user${user.id == null ? '' : '/${user.id}'}',
      data: user.toJson(),
      options: Options(contentType: Headers.jsonContentType),
    );
  }
}

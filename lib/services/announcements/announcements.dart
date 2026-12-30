import 'package:dio/dio.dart';
import 'package:mml_admin/models/announcements/announcement.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/common/api.dart';

/// Service to manage the announcements shown to the clients.
class AnnouncementService {
  /// Instance of the announcement service.
  static final AnnouncementService _instance = AnnouncementService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Private constructor of the service.
  AnnouncementService._();

  /// Returns the singleton instance of the [AnnouncementService].
  static AnnouncementService getInstance() {
    return _instance;
  }

  /// Loads a list of announcements filtered by [filter] with given [offset].
  Future<ModelList> get(String? filter, int? offset, int? take) async {
    var response = await _apiService.get(
      '/media/notification/list',
      queryParameters: {
        'filter': ?filter,
        'skip': ?offset?.toString(),
        'take': ?take?.toString(),
      },
    );

    return ApiService.toModelList(
      response.data,
      Announcement.fromJson,
      offset: offset,
    );
  }

  /// Loads the announcement with the given [id].
  Future<Announcement> getAnnouncement(String id) async {
    var response = await _apiService.get('/media/notification/$id');

    return Announcement.fromJson(response.data);
  }

  /// Creates or updates the [announcement].
  Future<void> update(Announcement announcement) async {
    await _apiService.post('/media/notification', data: announcement.toJson());
  }

  /// Removes the announcements with the given [ids].
  Future<void> delete(List<String> ids) async {
    await _apiService.post(
      '/media/notification/deleteList',
      data: ids,
      options: Options(contentType: Headers.jsonContentType),
    );
  }
}

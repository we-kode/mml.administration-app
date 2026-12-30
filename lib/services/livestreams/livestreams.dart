import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/livestreams/audio_device.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/models/livestreams/livestream_capabilities.dart';
import 'package:mml_admin/models/livestreams/livestream_channel.dart';
import 'package:mml_admin/models/livestreams/push_credentials.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/common/api.dart';

/// Loads and changes livestreams of the server.
class LivestreamService {
  /// Instance of the livestream service.
  static final LivestreamService _instance = LivestreamService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService;

  /// Private constructor of the service.
  LivestreamService._([ApiService? apiService])
    : _apiService = apiService ?? ApiService.getInstance();

  /// Creates a service, that accesses the server with the [apiService].
  @visibleForTesting
  factory LivestreamService.withApi(ApiService apiService) {
    return LivestreamService._(apiService);
  }

  /// Returns the singleton instance of the [LivestreamService].
  static LivestreamService getInstance() {
    return _instance;
  }

  /// Loads a list of livestream items filtered by [filter] with given [offset].
  Future<ModelList> get(String? filter, int? offset, int? take) async {
    return _apiService.page(
      '/media/livestream/list',
      Livestream.fromJson,
      filter: filter,
      offset: offset,
      take: take,
      method: 'POST',
    );
  }

  /// Removes all livestreams [ids].
  Future<void> delete(List<String> ids) async {
    await _apiService.post(
      '/media/livestream/deleteList',
      data: ids,
      options: Options(contentType: 'application/json'),
    );
  }

  /// Loads stream settings of item by [id].
  Future<Livestream> getLivestream(String id) async {
    var response = await _apiService.get('/media/livestream/$id');

    return Livestream.fromJson(response.data);
  }

  /// Creates or updates the livestream [stream] and returns its id, which
  /// servers before 4.1.0 do not return.
  Future<String?> update(Livestream stream) async {
    final response = await _apiService.post(
      '/media/livestream',
      data: stream.toJson(),
    );
    final data = response.data;
    return data is Map ? data['recordId'] as String? : null;
  }

  /// Assigns items to groups.
  Future assign(
    List<String> items,
    List<String> initGroups,
    List<String> groups,
  ) async {
    await _apiService.post(
      '/media/livestream/assign',
      data: <String, dynamic>{
        "items": items,
        "groups": groups,
        "initGroups": initGroups,
      },
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Replaces the groups of the livestream [id] with [groups].
  Future setGroups(String id, List<String> groups) => assign([id], [], groups);

  /// Loads assigend groups
  Future<ModelList> assignedGroups(List<String> items) async {
    var response = await _apiService.post(
      '/media/livestream/assignedGroups',
      data: items,
      options: Options(contentType: Headers.jsonContentType),
    );

    return ApiService.toModelList(response.data, Group.fromJson);
  }

  /// Loads the paths of livestreams or null, if the server is older than
  /// 4.1.0 and does not support the livestream sources.
  Future<LivestreamCapabilities?> getCapabilities() async {
    try {
      var response = await _apiService.get('/media/livestream/capabilities');
      return LivestreamCapabilities.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }

      rethrow;
    }
  }

  /// Starts the livestream [id], if it is [stopped], otherwise stops it.
  Future<void> startOrStop(String id, {required bool stopped}) =>
      stopped ? start(id) : stop(id);

  /// Starts the livestream [id].
  Future<void> start(String id) async {
    await _apiService.post('/media/livestream/$id/start');
  }

  /// Stops the livestream [id], so nobody can listen.
  Future<void> stop(String id) async {
    await _apiService.post('/media/livestream/$id/stop');
  }

  /// Creates new credentials for sending to the livestream [id]. Former
  /// credentials stop working.
  Future<PushCredentials> createPushCredentials(String id) async {
    var response = await _apiService.post(
      '/media/livestream/$id/pushCredentials',
    );
    return PushCredentials.fromJson(response.data);
  }

  /// Removes the credentials for sending to the livestream [id].
  Future<void> removePushCredentials(String id) async {
    await _apiService.delete('/media/livestream/$id/pushCredentials');
  }

  /// Loads the sound cards of the server or, if [virtual], the sources of its
  /// sound server for virtual sound cards.
  Future<List<AudioDevice>> getDevices({bool virtual = false}) async {
    var response = await _apiService.get(
      '/media/livestream/devices',
      queryParameters: virtual ? {'virtual': 'true'} : null,
    );
    return List<AudioDevice>.from(
      (response.data as List).map((item) => AudioDevice.fromJson(item)),
    );
  }

  /// Loads [take] channels from [skip] on of the channel server at [url] with
  /// [apiKey] and returns them with the count of all channels. Without api key
  /// the stored key of the livestream [recordId] is used.
  Future<({List<LivestreamChannel> items, int totalCount})> getChannels(
    String url,
    String? apiKey,
    String? recordId, {
    int skip = 0,
    int take = 50,
  }) async {
    var response = await _apiService.post(
      '/media/livestream/channels',
      queryParameters: {'skip': '$skip', 'take': '$take'},
      data: {'url': url, 'apiKey': apiKey, 'recordId': recordId},
      // The form shows an unreachable channel server at the source.
      options: Options(
        contentType: Headers.jsonContentType,
        extra: {ApiService.silentKey: true},
      ),
    );
    return (
      items: List<LivestreamChannel>.from(
        (response.data['items'] as List).map(
          (item) => LivestreamChannel.fromJson(item),
        ),
      ),
      totalCount: response.data['totalCount'] as int,
    );
  }

  /// Removes the stored credentials of the source of the livestream with the
  /// [id] at once.
  Future<void> removeSecret(String id) async {
    await _apiService.delete('/media/livestream/$id/secret');
  }

  /// Checks whether the source of [stream] can be reached and sends a
  /// supported format. Returns no code, if it works, otherwise the error code
  /// and, if the server knows it, the reason with the http status or the sent
  /// content type of the source.
  Future<({String? code, String? reason, int? status, String? contentType})>
  test(Livestream stream) async {
    var response = await _apiService.post(
      '/media/livestream/test',
      data: stream.toJson(),
      options: Options(contentType: Headers.jsonContentType),
    );
    final data = response.data as Map<String, dynamic>;
    return (
      code: data['code'] as String?,
      reason: data['reason'] as String?,
      status: data['status'] as int?,
      contentType: data['contentType'] as String?,
    );
  }
}

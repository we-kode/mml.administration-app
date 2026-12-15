import 'package:dio/dio.dart';
import 'package:mml_admin/models/livestreams/audio_device.dart';
import 'package:mml_admin/models/group.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/models/livestreams/livestream_capabilities.dart';
import 'package:mml_admin/models/livestreams/livestream_channel.dart';
import 'package:mml_admin/models/livestreams/push_credentials.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/services/api.dart';

/// Loads and changes livestreams of the server.
class LivestreamService {
  /// Instance of the livestream service.
  static final LivestreamService _instance = LivestreamService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Private constructor of the service.
  LivestreamService._();

  /// Returns the singleton instance of the [LivestreamService].
  static LivestreamService getInstance() {
    return _instance;
  }

  /// Loads a list of livestream items filtered by [filter] with given [offset].
  Future<ModelList> get(String? filter, int? offset, int? take) async {
    var params = <String, String?>{};

    if (filter != null) {
      params['filter'] = filter;
    }

    if (offset != null) {
      params['skip'] = offset.toString();
    }

    if (take != null) {
      params['take'] = take.toString();
    }

    var response = await _apiService.request(
      '/media/livestream/list',
      queryParameters: params,
      options: Options(method: 'POST'),
    );

    return ModelList(
      List<Livestream>.from(
        response.data['items'].map((item) => Livestream.fromJson(item)),
      ),
      offset ?? 0,
      response.data["totalCount"],
    );
  }

  /// Removes all livestreams [ids].
  Future<void> delete(List<String> ids) async {
    await _apiService.request(
      '/media/livestream/deleteList',
      data: ids,
      options: Options(method: 'POST', contentType: 'application/json'),
    );
  }

  /// Loads stream settings of item by [id].
  Future<Livestream> getLivestream(String id) async {
    var response = await _apiService.request(
      '/media/livestream/$id',
      options: Options(method: 'GET'),
    );

    return Livestream.fromJson(response.data);
  }

  /// Creates or updates the livestream [stream] and returns its id, which
  /// servers before 4.1.0 do not return.
  Future<String?> update(Livestream stream) async {
    final response = await _apiService.request(
      '/media/livestream',
      data: stream.toJson(),
      options: Options(method: 'POST'),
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
    await _apiService.request(
      '/media/livestream/assign',
      data: <String, dynamic>{
        "items": items,
        "groups": groups,
        "initGroups": initGroups,
      },
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
  }

  /// Loads assigend groups
  Future<ModelList> assignedGroups(List<String> items) async {
    var response = await _apiService.request(
      '/media/livestream/assignedGroups',
      data: items,
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );

    return ModelList(
      List<Group>.from(
        response.data['items'].map((item) => Group.fromJson(item)),
      ),
      0,
      response.data["totalCount"],
    );
  }

  /// Loads the paths of livestreams or null, if the server is older than
  /// 4.1.0 and does not support the livestream sources.
  Future<LivestreamCapabilities?> getCapabilities() async {
    try {
      var response = await _apiService.request(
        '/media/livestream/capabilities',
        options: Options(method: 'GET'),
      );
      return LivestreamCapabilities.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }

      rethrow;
    }
  }

  /// Starts the livestream [id].
  Future<void> start(String id) async {
    await _apiService.request(
      '/media/livestream/$id/start',
      options: Options(method: 'POST'),
    );
  }

  /// Stops the livestream [id], so nobody can listen.
  Future<void> stop(String id) async {
    await _apiService.request(
      '/media/livestream/$id/stop',
      options: Options(method: 'POST'),
    );
  }

  /// Creates new credentials for sending to the livestream [id]. Former
  /// credentials stop working.
  Future<PushCredentials> createPushCredentials(String id) async {
    var response = await _apiService.request(
      '/media/livestream/$id/pushCredentials',
      options: Options(method: 'POST'),
    );
    return PushCredentials.fromJson(response.data);
  }

  /// Removes the credentials for sending to the livestream [id].
  Future<void> removePushCredentials(String id) async {
    await _apiService.request(
      '/media/livestream/$id/pushCredentials',
      options: Options(method: 'DELETE'),
    );
  }

  /// Loads the sound cards of the server or, if [virtual], the sources of its
  /// sound server for virtual sound cards.
  Future<List<AudioDevice>> getDevices({bool virtual = false}) async {
    var response = await _apiService.request(
      '/media/livestream/devices',
      queryParameters: virtual ? {'virtual': 'true'} : null,
      options: Options(method: 'GET'),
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
    var response = await _apiService.request(
      '/media/livestream/channels',
      queryParameters: {'skip': '$skip', 'take': '$take'},
      data: {'url': url, 'apiKey': apiKey, 'recordId': recordId},
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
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
    await _apiService.request(
      '/media/livestream/$id/secret',
      options: Options(method: 'DELETE'),
    );
  }

  /// Checks whether the source of [stream] can be reached and sends a
  /// supported format. Returns no code, if it works, otherwise the error code
  /// and, if the server knows it, the reason with the http status or the sent
  /// content type of the source.
  Future<({String? code, String? reason, int? status, String? contentType})>
  test(Livestream stream) async {
    var response = await _apiService.request(
      '/media/livestream/test',
      data: stream.toJson(),
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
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

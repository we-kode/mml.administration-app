import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/models/clients/client_tag_filter.dart';
import 'package:mml_admin/models/clients/connection_settings.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/common/secure_storage.dart';
import 'package:mml_admin/types/clients/confirmation_result.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';

/// Service that handles the clients data of the server.
class ClientService {
  /// Instance of the client service.
  static final ClientService _instance = ClientService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService;

  /// Private constructor of the service.
  ClientService._([ApiService? apiService])
    : _apiService = apiService ?? ApiService.getInstance();

  /// Creates a service, that accesses the server with the [apiService].
  @visibleForTesting
  factory ClientService.withApi(ApiService apiService) {
    return ClientService._(apiService);
  }

  /// Returns the singleton instance of the [ClientService].
  static ClientService getInstance() {
    return _instance;
  }

  /// Returns a list of clients with the amount of [take] that match the given
  /// [filter] starting from the [offset].
  Future<ModelList> getClients(
    String? filter,
    int? offset,
    int? take,
    ClientTagFilter? tagfilter,
  ) async {
    return _apiService.page(
      '/identity/client/list',
      Client.fromJson,
      filter: filter,
      offset: offset,
      take: take,
      method: 'POST',
      data: tagfilter != null ? tagfilter.toJson() : <String, dynamic>{},
    );
  }

  /// Deletes the clients with the given [clientIds] on the server.
  Future<void> deleteClients(List<String> clientIds) async {
    await _apiService.post(
      '/identity/client/deleteList',
      data: clientIds,
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Paths of the transfers of the data, which a client backed up on the
  /// server.
  static const List<String> transferPaths = [
    '/media/favorite/transfer',
    '/media/clientSettings/transfer',
  ];

  /// Copies the favorites and the personal settings, which the client
  /// [sourceClientId] backed up on the server, to the client [targetClientId].
  /// Both clients stay independent afterwards.
  ///
  /// Transfers the server does not support are skipped, because it stores no
  /// such data.
  Future<void> transferData(
    String sourceClientId,
    String targetClientId,
  ) async {
    for (final path in transferPaths) {
      try {
        await _apiService.post(
          path,
          data: {
            'sourceClientId': sourceClientId,
            'targetClientId': targetClientId,
          },
          options: Options(contentType: Headers.jsonContentType),
        );
      } on DioException catch (e) {
        if (!e.isNotFound) {
          rethrow;
        }
      }
    }
  }

  /// Copies the data of the client [sourceClientId] like [transferData] and
  /// deletes the source client afterwards. The source client is kept, if a
  /// transfer fails.
  Future<void> transferDataAndDelete(
    String sourceClientId,
    String targetClientId,
  ) async {
    await transferData(sourceClientId, targetClientId);
    await deleteClients([sourceClientId]);
  }

  /// Updates the given [Client] on the server.
  Future<void> updateClient(Client client) async {
    await _apiService.post('/identity/client', data: client.toJson());
  }

  /// Confirms, that the waiting client with the [id] is the expected device,
  /// with the entered [code], by comparing it or, if its app shows no code,
  /// [withoutCode].
  Future<ConfirmationResult> confirmClient(
    String id, {
    String? code,
    bool withoutCode = false,
  }) async {
    try {
      await _apiService.post(
        '/identity/client/$id/confirm',
        data: {'code': code, 'withoutCode': withoutCode},
        options: Options(contentType: Headers.jsonContentType),
      );
      return ConfirmationResult.confirmed;
    } on DioException catch (e) {
      if (e.response?.data == 'WRONG_CODE') {
        return ConfirmationResult.wrongCode;
      }
      if (e.isNotFound || e.response?.data == 'CLIENT_REJECTED') {
        return ConfirmationResult.rejected;
      }
      rethrow;
    }
  }

  /// Loads the client with the given [id] from the server.
  ///
  /// Returns the [Client] instance or null if the client was not found.
  Future<Client> getClient(String id) async {
    var response = await _apiService.get('/identity/client/$id');

    return Client.fromJson(response.data);
  }

  /// Loads the connection settings for a client app.
  ///
  /// Uses the server name announced by the server or the server of the admin
  /// app, if none is announced.
  Future<ConnectionSettings> getConnectionSettings() async {
    final server = await SecureStorageService.getInstance().get(
      StorageKey.serverName,
    );
    var response = await _apiService.get(
      '/identity/client/connection_settings',
      queryParameters: {'serverName': server},
    );

    response.data['serverName'] ??= server;

    return ConnectionSettings.fromJson(response.data);
  }

  /// Assigns clients to groups.
  Future assignClients(
    List<String> clients,
    List<String> initialGroups,
    List<String> groups,
  ) async {
    await _apiService.post(
      '/identity/client/assign',
      data: <String, dynamic>{
        "items": clients,
        "groups": groups,
        "initGroups": initialGroups,
      },
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Loads assigend groups from clients
  Future<ModelList> assignedGroups(List<String> clients) async {
    var response = await _apiService.post(
      '/identity/client/assignedGroups',
      data: clients,
      options: Options(contentType: Headers.jsonContentType),
    );

    return ApiService.toModelList(response.data, Group.fromJson);
  }
}

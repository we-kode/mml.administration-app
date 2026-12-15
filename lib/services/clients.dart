import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/client.dart';
import 'package:mml_admin/models/client_tag_filter.dart';
import 'package:mml_admin/models/connection_settings.dart';
import 'package:mml_admin/models/group.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/services/api.dart';
import 'package:mml_admin/services/secure_storage.dart';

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
      '/identity/client/list',
      queryParameters: params,
      data: tagfilter != null ? tagfilter.toJson() : <String, dynamic>{},
      options: Options(method: 'POST'),
    );

    return ModelList(
      List<Client>.from(
        response.data['items'].map((item) => Client.fromJson(item)),
      ),
      offset ?? 0,
      response.data["totalCount"],
    );
  }

  /// Deletes the clients with the given [clientIds] on the server.
  Future<void> deleteClients(List<String> clientIds) async {
    await _apiService.request(
      '/identity/client/deleteList',
      data: clientIds,
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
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
        await _apiService.request(
          path,
          data: {
            'sourceClientId': sourceClientId,
            'targetClientId': targetClientId,
          },
          options: Options(
            method: 'POST',
            contentType: Headers.jsonContentType,
          ),
        );
      } on DioException catch (e) {
        if (e.response?.statusCode != HttpStatus.notFound) {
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
    await _apiService.request(
      '/identity/client',
      data: client.toJson(),
      options: Options(method: 'POST'),
    );
  }

  /// Loads the client with the given [id] from the server.
  ///
  /// Returns the [Client] instance or null if the client was not found.
  Future<Client> getClient(String id) async {
    var response = await _apiService.request(
      '/identity/client/$id',
      options: Options(method: 'GET'),
    );

    return Client.fromJson(response.data);
  }

  /// Loads the connection settings for a client app.
  ///
  /// Uses the server name announced by the server or the server of the admin
  /// app, if none is announced.
  Future<ConnectionSettings> getConnectionSettings() async {
    var response = await _apiService.request(
      '/identity/client/connection_settings',
      options: Options(method: 'GET'),
    );

    response.data['serverName'] ??= await SecureStorageService.getInstance()
        .get(SecureStorageService.serverNameStorageKey);

    return ConnectionSettings.fromJson(response.data);
  }

  /// Assigns clients to groups.
  Future assignClients(
    List<String> clients,
    List<String> initialGroups,
    List<String> groups,
  ) async {
    await _apiService.request(
      '/identity/client/assign',
      data: <String, dynamic>{
        "items": clients,
        "groups": groups,
        "initGroups": initialGroups,
      },
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
  }

  /// Loads assigend groups from clients
  Future<ModelList> assignedGroups(List<String> clients) async {
    var response = await _apiService.request(
      '/identity/client/assignedGroups',
      data: clients,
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
}

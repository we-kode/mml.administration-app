import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/records/record_folder.dart';
import 'package:mml_admin/models/share/share_link.dart';
import 'package:mml_admin/models/share/share_options.dart';
import 'package:mml_admin/models/share/share_response.dart';
import 'package:mml_admin/models/share/share_rule.dart';
import 'package:mml_admin/models/share/share_settings.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/library/covers.dart';
import 'package:mml_admin/types/library/library_section.dart';
import 'package:mml_admin/services/common/secure_storage.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';

/// Service that creates share links and handles their settings and rules.
class ShareService {
  /// Instance of the share service.
  static final ShareService _instance = ShareService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService;

  /// Instance of the [SecureStorageService] the local defaults are stored in.
  final SecureStorageService _storage = SecureStorageService.getInstance();

  /// Private constructor of the service.
  ShareService._([ApiService? apiService])
    : _apiService = apiService ?? ApiService.getInstance();

  /// Creates a service, that accesses the server with the [apiService].
  @visibleForTesting
  factory ShareService.withApi(ApiService apiService) {
    return ShareService._(apiService);
  }

  /// Returns the singleton instance of the [ShareService].
  static ShareService getInstance() {
    return _instance;
  }

  /// Checks whether the server supports share links. Servers without share
  /// links answer with not found.
  Future<bool> isSupported() async {
    try {
      await getSettings();
    } on DioException catch (e) {
      return !e.isNotFound;
    }

    return true;
  }

  /// Loads the options used as defaults for new share links. Listening is
  /// allowed by default only if no defaults were saved before.
  Future<ShareOptions> loadDefaults() async {
    var storedHours = await _storage.get(StorageKey.shareValidForHours);
    var hours = int.tryParse(storedHours ?? '');
    var singleUse = await _storage.get(StorageKey.shareSingleUse);
    var allowListening = await _storage.get(StorageKey.shareAllowListening);

    return ShareOptions(
      validForHours: ShareOptions.validForHoursChoices.contains(hours)
          ? hours!
          : ShareOptions.validForHoursChoices.last,
      singleUse: singleUse?.toLowerCase() != 'false',
      allowListening: allowListening == null
          ? storedHours == null && singleUse == null
          : allowListening.toLowerCase() != 'false',
    );
  }

  /// Whether share links are created with the defaults without asking.
  Future<bool> useDefaults() async {
    return _storage.getFlag(StorageKey.shareUseDefaults);
  }

  /// Saves the [options] as defaults and whether they are used without asking.
  Future<void> saveDefaults(ShareOptions options, bool useDefaults) async {
    await _storage.set(
      StorageKey.shareValidForHours,
      options.validForHours.toString(),
    );
    await _storage.setFlag(StorageKey.shareSingleUse, options.singleUse);
    await _storage.setFlag(
      StorageKey.shareAllowListening,
      options.allowListening,
    );
    await _storage.setFlag(StorageKey.shareUseDefaults, useDefaults);
  }

  /// Creates a share link for the records with the [recordIds] and within the
  /// [folders].
  Future<ShareResponse> create({
    required List<String> recordIds,
    required List<RecordFolder> folders,
    required ShareOptions options,
  }) async {
    var response = await _apiService.post(
      '/media/share',
      data: {
        'records': recordIds,
        'folders': folders.map((e) => e.toJson()).toList(),
        'validForHours': options.validForHours,
        'singleUse': options.singleUse,
        'allowListening': options.allowListening,
      },
      options: Options(contentType: Headers.jsonContentType),
    );
    var serverName = await _storage.get(StorageKey.serverName);

    return ShareResponse(
      url: 'https://$serverName/media/s/download/${response.data['token']}',
      shared: response.data['shared'],
      skipped: response.data['skipped'],
    );
  }

  /// Loads the active share links of the current admin.
  Future<List<ShareLink>> getLinks() async {
    var response = await _apiService.get('/media/share/links');

    return List<ShareLink>.from(
      (response.data as List).map((e) => ShareLink.fromJson(e)),
    );
  }

  /// Deletes the share link with the [id], so it can not be used anymore.
  Future<void> deleteLink(String id) async {
    await _apiService.delete('/media/share/$id');
  }

  /// Loads the server settings that control the share links of clients.
  Future<ShareSettings> getSettings() async {
    var response = await _apiService.get('/media/share/settings');

    return ShareSettings.fromJson(response.data);
  }

  /// Saves the server settings that control the share links of clients.
  Future<void> saveSettings(ShareSettings settings) async {
    await _apiService.post(
      '/media/share/settings',
      data: settings.toJson(),
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Loads a list of share rules filtered by [filter] with given [offset].
  /// With [reference] only rules with this entry of the catalog are loaded.
  Future<ModelList> getRules(
    String? filter,
    int? offset,
    int? take, {
    (LibrarySection, String)? reference,
  }) async {
    var response = await _apiService.get(
      '/media/shareRule',
      queryParameters: {
        'filter': ?filter,
        'skip': ?offset?.toString(),
        'take': ?take?.toString(),
        ...?CoverService.referenceQuery(reference),
      },
    );

    return ApiService.toModelList(
      response.data,
      ShareRule.fromJson,
      offset: offset,
    );
  }

  /// Loads the share rule with the given [id].
  Future<ShareRule> getRule(String id) async {
    var response = await _apiService.get('/media/shareRule/$id');

    return ShareRule.fromJson(response.data);
  }

  /// Creates or updates the [rule].
  Future<void> saveRule(ShareRule rule) async {
    await _apiService.post(
      '/media/shareRule',
      data: rule.toRequest(),
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Removes the share rules with the given [ids].
  Future<void> deleteRules(List<String> ids) async {
    await _apiService.post(
      '/media/shareRule/deleteList',
      data: ids,
      options: Options(contentType: Headers.jsonContentType),
    );
  }
}

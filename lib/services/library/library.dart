import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/library/library_entry.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/library/library_section.dart';
import 'package:mml_admin/types/roles/permissions.dart';

/// Service that manages the genres, artists and albums of the records.
class LibraryService {
  static final LibraryService _instance = LibraryService.withApi(
    ApiService.getInstance(),
  );

  final ApiService _api;

  /// Whether the server has a catalog, false as long as it is not known.
  final ValueNotifier<bool> supported = ValueNotifier(false);

  /// Creates a service, that accesses the server with the [_api].
  @visibleForTesting
  LibraryService.withApi(this._api);

  /// Returns the singleton instance of the [LibraryService].
  static LibraryService getInstance() => _instance;

  /// Checks whether the server has a catalog with a request the admin may
  /// send. Older servers answer with not found.
  Future<void> refresh() async {
    var permissions = PermissionService.getInstance();
    var path = permissions.can(coverPermissions)
        ? '/media/cover'
        : [
            for (var section in LibrarySection.values)
              if (permissions.can([section.view])) _path(section),
          ].firstOrNull;
    if (path == null) {
      supported.value = false;
      return;
    }

    try {
      await _api.get(path, queryParameters: {'take': 1});
      supported.value = true;
    } on DioException catch (e) {
      if (e.isNotFound) {
        supported.value = false;
      }
    }
  }

  /// Permissions of which one is needed to load covers.
  static const List<String> coverPermissions = [
    Permissions.coversView,
    Permissions.recordsEdit,
    Permissions.recordsUpload,
  ];

  /// Loads a chunk of the entries of the [section], whose names contain the
  /// [filter]. With [unassigned] only entries used nowhere are loaded.
  Future<ModelList> list(
    LibrarySection section, {
    String? filter,
    int? offset,
    int? take,
    bool unassigned = false,
  }) => _api.page(
    _path(section),
    LibraryEntry.fromJson,
    filter: filter,
    offset: offset,
    take: take,
    queryParameters: {'unassigned': unassigned},
  );

  /// Loads the entry with the [id].
  Future<LibraryEntry> get(LibrarySection section, String id) async =>
      LibraryEntry.fromJson((await _api.get('${_path(section)}/$id')).data);

  /// Adds an entry with the [name]. Returns the entry, which has the name
  /// already and prevented it, or null.
  Future<LibraryEntry?> create(LibrarySection section, String name) async =>
      (await conflicts(
        () => _api.post(_path(section), data: {'name': name}),
        LibraryEntry.fromJson,
      )).firstOrNull;

  /// Changes the [name] of the entry with the [id]. Returns the other entry,
  /// which has the name already and prevented the change, or null.
  Future<LibraryEntry?> rename(
    LibrarySection section,
    String id,
    String name,
  ) async => (await conflicts(
    () => _api.post('${_path(section)}/$id', data: {'name': name}),
    LibraryEntry.fromJson,
  )).firstOrNull;

  /// Replaces the entry with the [id] everywhere by the one with the
  /// [targetId] and deletes it.
  Future<void> merge(LibrarySection section, String id, String targetId) =>
      _api.post('${_path(section)}/$id/merge/$targetId');

  /// Deletes the entries with the [ids]. Returns the entries still used,
  /// which prevented deleting any of them.
  Future<List<LibraryEntry>> delete(LibrarySection section, List<String> ids) =>
      conflicts(
        () => _api.post(
          '${_path(section)}/deleteList',
          data: ids,
          options: Options(contentType: Headers.jsonContentType),
        ),
        LibraryEntry.fromJson,
      );

  /// Runs the [request] and returns the entries, which prevented the change,
  /// created with [fromJson].
  static Future<List<T>> conflicts<T>(
    Future<void> Function() request,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    try {
      await request();
      return [];
    } on DioException catch (e) {
      if (e.response?.statusCode == HttpStatus.conflict) {
        return [for (var item in e.response!.data) fromJson(item)];
      }

      rethrow;
    }
  }

  static String _path(LibrarySection section) =>
      '/media/library/${section.name}';
}

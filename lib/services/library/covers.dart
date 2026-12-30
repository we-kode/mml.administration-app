import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/library/library.dart';
import 'package:mml_admin/types/library/library_section.dart';

/// Service that manages the covers of the cover library.
class CoverService {
  static final CoverService _instance = CoverService.withApi(
    ApiService.getInstance(),
  );

  final ApiService _api;

  /// Creates a service, that accesses the server with the [_api].
  @visibleForTesting
  CoverService.withApi(this._api);

  /// Returns the singleton instance of the [CoverService].
  static CoverService getInstance() => _instance;

  /// Loads a chunk of the covers and their total number. The [filter] is part
  /// of the name or of the artist or album of a record with the cover. With
  /// [unassigned] only unused covers are loaded, with [reference] those,
  /// which are the default of the entry with the id in the section.
  Future<(List<Cover>, int)> list({
    String? filter,
    int? offset,
    int? take,
    bool unassigned = false,
    (LibrarySection, String)? reference,
  }) async {
    var response = await _api.get(
      '/media/cover',
      queryParameters: {
        'filter': filter,
        'skip': offset,
        'take': take,
        'unassigned': unassigned,
        ...?referenceQuery(reference),
      },
    );
    return (
      [for (var item in response.data['items']) Cover.fromJson(item)],
      response.data['totalCount'] as int,
    );
  }

  /// Returns the query parameters restricting a list to the entry of the
  /// [reference].
  static Map<String, dynamic>? referenceQuery(
    (LibrarySection, String)? reference,
  ) => switch (reference) {
    (LibrarySection.genres, var id) => {'genre': id},
    (LibrarySection.artists, var id) => {'artist': id},
    (LibrarySection.albums, var id) => {'album': id},
    _ => null,
  };

  /// Loads the cover with the [id].
  Future<Cover> get(String id) async =>
      Cover.fromJson((await _api.get('/media/cover/$id')).data);

  /// Creates or changes the [cover]. A given [image] replaces its image.
  /// Returns the other cover, which has the image already and prevented the
  /// change, or null.
  Future<Cover?> save(Cover cover, {Uint8List? image}) async {
    var id = cover.coverId;
    return (await LibraryService.conflicts(
      () => _api.post(
        id == null ? '/media/cover' : '/media/cover/$id',
        data: {
          ...cover.toRequest(),
          if (image != null) 'data': base64Encode(image),
        },
      ),
      Cover.fromJson,
    )).firstOrNull;
  }

  /// Replaces the cover with the [id] everywhere by the one with the
  /// [targetId] and deletes it.
  Future<void> merge(String id, String targetId) =>
      _api.post('/media/cover/$id/merge/$targetId');

  /// Deletes the covers with the [ids]. Returns the covers still used, which
  /// prevented deleting any of them.
  Future<List<Cover>> delete(List<String> ids) => LibraryService.conflicts(
    () => _api.post(
      '/media/cover/deleteList',
      data: ids,
      options: Options(contentType: Headers.jsonContentType),
    ),
    Cover.fromJson,
  );
}

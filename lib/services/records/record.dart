import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';
import 'package:mml_admin/extensions/common/multipartfile.dart';
import 'package:mml_admin/models/library/album.dart';
import 'package:mml_admin/models/library/artist.dart';
import 'package:mml_admin/models/library/genre.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/models/records/id3_tag_filter.dart';
import 'package:mml_admin/models/library/language.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/models/records/record_folder.dart';
import 'package:mml_admin/models/upload/upload_defaults.dart';
import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/models/upload/upload_tags.dart';
import 'package:mml_admin/services/common/api.dart';

/// Service that handles the records data of the server.
class RecordService {
  /// Instance of the record service.
  static final RecordService _instance = RecordService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Private constructor of the service.
  RecordService._();

  /// Returns the singleton instance of the [RecordService].
  static RecordService getInstance() {
    return _instance;
  }

  /// Uploads a [file] with the given [fileName] and associated [groups] to the server.
  /// A running upload is aborted when the [cancelToken] is canceled.
  /// [onSendProgress] is called with the sent and the total bytes.
  Future upload(
    File file,
    String fileName,
    List<String> groups, {
    UploadTags? tags,
    UploadBackup? backup,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    final lastModified = await file.lastModified();
    FormData formData = FormData.fromMap({
      "file": MultipartFileExtended.fromFileSync(file.path, filename: fileName),
    });
    formData.fields.add(MapEntry('LastModifiedDate', lastModified.toString()));
    for (String group in groups) {
      formData.fields.add(MapEntry('Groups', group));
    }
    if (backup != null) {
      formData.fields.add(MapEntry('Backup', jsonEncode(backup)));
    }
    if (tags != null) {
      formData.fields.add(MapEntry('Tags', jsonEncode(tags)));
      if (tags.image != null) {
        formData.files.add(
          MapEntry(
            'Cover',
            MultipartFile.fromBytes(tags.image!, filename: 'cover'),
          ),
        );
      }
    }
    await _apiService.post(
      '/media/upload',
      data: formData,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
    );
  }

  /// Returns which missing tags of a file with the [genre], [artist] and
  /// [album] the server adds after the upload. Older servers add none.
  Future<UploadDefaults> uploadDefaults(
    String? genre,
    String? artist,
    String? album,
  ) async {
    try {
      var response = await _apiService.post(
        '/media/upload/defaults',
        data: {'genre': genre, 'artist': artist, 'album': album},
      );
      return UploadDefaults.fromJson(response.data);
    } on DioException catch (e) {
      if (e.isNotFound ||
          e.response?.statusCode == HttpStatus.methodNotAllowed) {
        return const UploadDefaults();
      }

      rethrow;
    }
  }

  /// Returns a list of records with the amount of [take] that match the given
  /// [filter] starting from the [offset], sorted in the order [sort] (0 by
  /// date, 1 by album, 2 by artist, 3 by genre). With [cover] only records
  /// with the cover of this file name are loaded.
  Future<ModelList> getRecords(
    String? filter,
    int? offset,
    int? take,
    ID3TagFilter? tagFilter, {
    int sort = 0,
    String? cover,
  }) async {
    return _apiService.page(
      '/media/record/list',
      Record.fromJson,
      filter: filter,
      offset: offset,
      take: take,
      method: 'POST',
      data: {
        ...?tagFilter?.toJson(),
        if (sort != 0) 'sort': sort,
        if (cover != null) 'covers': [cover],
      },
    );
  }

  /// Returns a list of artists with the amount of [take] starting from the [offset] and with the passed [filter],
  Future<ModelList> getArtists(String? filter, int? offset, int? take) async {
    return _apiService.page(
      '/media/record/artists',
      Artist.fromJson,
      filter: filter,
      offset: offset,
      take: take,
    );
  }

  /// Returns a list of albums with the amount of [take] starting from the [offset] and with the passed [filter],
  Future<ModelList> getAlbums(String? filter, int? offset, int? take) async {
    return _apiService.page(
      '/media/record/albums',
      Album.fromJson,
      filter: filter,
      offset: offset,
      take: take,
    );
  }

  /// Returns a list of genres with the amount of [take] starting from the [offset] with the passed [filter],
  Future<ModelList> getGenres(String? filter, int? offset, int? take) async {
    return _apiService.page(
      '/media/record/genres',
      Genre.fromJson,
      filter: filter,
      offset: offset,
      take: take,
    );
  }

  /// Returns a list of languages with the amount of [take] starting from the [offset] with the passed [filter],
  Future<ModelList> getLanguages(String? filter, int? offset, int? take) async {
    return _apiService.page(
      '/media/record/languages',
      Language.fromJson,
      filter: filter,
      offset: offset,
      take: take,
    );
  }

  /// Deletes the records with the given [recordIds] on the server.
  Future<void> delete(List<String> recordIds) async {
    await _apiService.post(
      '/media/record/deleteList',
      data: recordIds,
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Loads the record with the given [id] from the server.
  ///
  /// Returns the [Record] instance or null if the record was not found.
  Future<Record> getRecord(String id) async {
    var response = await _apiService.get('/media/record/$id');

    return Record.fromJson(response.data);
  }

  /// Updates the given [Record] on the server. A given [cover] replaces the
  /// cover of the record, [coverId] chooses a cover of the library and
  /// [removeCover] removes it.
  Future<void> updateRecord(
    Record record, {
    Uint8List? cover,
    String? coverId,
    bool removeCover = false,
  }) async {
    await _apiService.post(
      '/media/record',
      data: {
        ...record.toJson(),
        if (cover != null) 'cover': base64Encode(cover),
        'coverId': ?coverId,
        if (removeCover) 'removeCover': true,
      },
    );
  }

  /// Returns a list of record folder group with the amount of [take] that match the given
  /// [filter] starting from the [offset].
  Future<ModelList> getRecordsFolder(
    String? filter,
    int? offset,
    int? take,
    ID3TagFilter subfilter,
  ) async {
    return _apiService.page(
      '/media/record/listFolder',
      RecordFolder.fromJson,
      filter: filter,
      offset: offset,
      take: take,
      method: 'POST',
      data: subfilter.toJson(),
    );
  }

  /// Deletes all records within the given folders in [list].
  Future<void> deleteFolder(List<RecordFolder> list) async {
    await _apiService.post(
      '/media/record/deleteFolders',
      data: list,
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Assigns items to groups.
  Future assign(
    List<String> items,
    List<String> initGroups,
    List<String> groups,
  ) async {
    await _apiService.post(
      '/media/record/assign',
      data: <String, dynamic>{
        "items": items,
        "groups": groups,
        "initGroups": initGroups,
      },
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Assigns folders to selectedGroups.
  Future assignFolders(
    List<RecordFolder> list,
    List<String> initGroups,
    List<String> selectedGroups,
  ) async {
    await _apiService.post(
      '/media/record/assignFolder',
      data: <String, dynamic>{
        "items": list,
        "groups": selectedGroups,
        "initGroups": initGroups,
      },
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Locks or unlocks all records in [list].
  Future lock(List<String> list) async {
    await _apiService.post(
      '/media/record/lock',
      data: <String, dynamic>{"items": list},
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Locks or unlocks all items of the folders [list].
  Future lockFolders(List<RecordFolder> list) async {
    await _apiService.post(
      '/media/record/lockFolder',
      data: <String, dynamic>{"items": list},
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Loads assigend groups
  Future<ModelList> assignedGroups(List<String> items) async {
    var response = await _apiService.post(
      '/media/record/assignedGroups',
      data: items,
      options: Options(contentType: Headers.jsonContentType),
    );

    return ApiService.toModelList(response.data, Group.fromJson);
  }

  Future<ModelList> assignedFolderGroups(List<RecordFolder> items) async {
    var response = await _apiService.post(
      '/media/record/assignedFolderGroups',
      data: items,
      options: Options(contentType: Headers.jsonContentType),
    );

    return ApiService.toModelList(response.data, Group.fromJson);
  }
}

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/settings/genre_bitrate.dart';
import 'package:mml_admin/models/settings/settings.dart';
import 'package:mml_admin/services/common/api.dart';

/// Service that handles the settings of the records on the server: the
/// compression, the validation of uploads and the bitrates of the genres.
class RecordSettingsService {
  /// Instance of the record settings service.
  static final RecordSettingsService _instance = RecordSettingsService._();

  final ApiService _apiService = ApiService.getInstance();

  RecordSettingsService._();

  /// Returns the singleton instance of the [RecordSettingsService].
  static RecordSettingsService getInstance() => _instance;

  /// Loads the settings for records
  Future<Settings> getSettings() async {
    var response = await _apiService.get('/media/settings');

    return Settings.fromJson(response.data);
  }

  /// Saves the record settings
  Future<void> saveSettings(Settings settings) async {
    await _apiService.post(
      '/media/settings',
      data: settings.toJson(),
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Loads the validation settings for records.
  Future<RecordValidation> getValidationSettings() async {
    var response = await _apiService.get('/media/settings/UploadValidation');

    if (response.data == null || response.data.isEmpty) {
      return RecordValidation();
    }

    return RecordValidation.fromJson(json.decode(response.data));
  }

  /// Saves the record validation settings.
  Future<void> saveValidationSettings(RecordValidation settings) async {
    await _apiService.post(
      '/media/settings/UploadValidation',
      data: Map<String, String>.from(<String, String>{
        "value": json.encode(settings.toJson()),
      }),
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Load all existing [GenreBitrate].
  Future<List<GenreBitrate>> loadBitrates() async {
    var response = await _apiService.get('/media/record/bitrates');

    return List<GenreBitrate>.from(
      response.data['items'].map((item) => GenreBitrate.fromJson(item)),
    );
  }

  /// Saves the given [bitrates] of the genres.
  Future<void> updateBitrates(List<GenreBitrate> bitrates) async {
    await _apiService.post(
      '/media/record/bitrates',
      data: bitrates,
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// Deletes one [GenreBitrate].
  Future<void> deleteBitrate(GenreBitrate bitrate) async {
    if (bitrate.genreId == null || bitrate.genreId!.isEmpty) {
      return;
    }
    await _apiService.delete(
      '/media/record/bitrate/${bitrate.genreId}',
      options: Options(contentType: Headers.jsonContentType),
    );
  }
}

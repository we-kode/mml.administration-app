import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';
import 'package:mml_admin/services/common/api.dart';

/// Service that knows the audio formats the server accepts.
class UploadFormatsService {
  static final UploadFormatsService _instance = UploadFormatsService.withApi(
    ApiService.getInstance(),
  );

  static const List<String> _mp3 = ['mp3'];

  final ApiService _api;

  /// File extensions of the accepted files without dot. Older servers only
  /// accept MP3 files.
  final ValueNotifier<List<String>> extensions = ValueNotifier(_mp3);

  /// Whether the server accepts metadata for files, which have no tags.
  final ValueNotifier<bool> supportsTagging = ValueNotifier(false);

  /// Creates a service, that accesses the server with the [_api].
  @visibleForTesting
  UploadFormatsService.withApi(this._api);

  /// Returns the singleton instance of the [UploadFormatsService].
  static UploadFormatsService getInstance() => _instance;

  /// Loads the formats from the server. Older servers answer with not found.
  Future<void> refresh() async {
    try {
      var response = await _api.get('/media/upload/formats');
      extensions.value = List<String>.from(response.data);
      supportsTagging.value = true;
    } on DioException catch (e) {
      if (e.isNotFound ||
          e.response?.statusCode == 405 ||
          e.response?.statusCode == 403) {
        extensions.value = _mp3;
        supportsTagging.value = false;
      }
    }
  }

  /// Whether the file at the [path] can be uploaded by its extension.
  bool accepts(String path) {
    var name = path.split(RegExp(r'[\\/]')).last;
    var dot = name.lastIndexOf('.');
    return dot >= 0 &&
        extensions.value.contains(name.substring(dot + 1).toLowerCase());
  }
}

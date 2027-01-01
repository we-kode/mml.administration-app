/// Keys of upload errors, which are not validation errors of the tags.
abstract final class UploadErrors {
  /// The server rejected the file as too large.
  static const String tooLarge = 'FILE_TOO_LARGE';

  /// The library contains the file already.
  static const String exists = 'FILE_EXISTS';

  /// The file is no valid audio file.
  static const String invalidMp3 = 'INVALID_FORMAT_MP3';

  /// The file is empty.
  static const String empty = 'INVALID_FILE_EMPTY';

  /// The upload failed unexpectedly.
  static const String unexpected = 'uploadValidFailed';
}

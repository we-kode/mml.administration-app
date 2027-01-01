/// State of a raw file in a tagging session.
enum TaggingState {
  /// The file was not saved yet.
  open,

  /// The file waits for its upload or is uploading.
  uploading,

  /// The file is part of the library.
  done,

  /// The upload failed or was cancelled.
  failed,
}

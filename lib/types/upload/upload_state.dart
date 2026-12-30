/// State of a file in the upload queue.
enum UploadState {
  /// The file waits for its upload.
  waiting,

  /// The file is uploading.
  uploading,

  /// The file was uploaded.
  done,

  /// The file was not uploaded, since its tags are invalid.
  invalid,

  /// The upload of the file failed.
  failed,

  /// The upload of the file was cancelled.
  cancelled;

  /// Whether the upload of the file is finished.
  bool get finished => this != waiting && this != uploading;
}

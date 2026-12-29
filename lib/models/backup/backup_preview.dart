/// Path of a record in the backup.
class BackupPreview {
  /// The path within the backup folder.
  final String path;

  /// Whether the records of a day easily get the same file name.
  final bool hasSimilarNames;

  /// Initializes the preview.
  const BackupPreview(this.path, {this.hasSimilarNames = false});

  /// Reads the preview of the server.
  factory BackupPreview.fromJson(Map<String, dynamic> json) => BackupPreview(
    json['path'],
    hasSimilarNames: json['hasSimilarNames'] ?? false,
  );
}

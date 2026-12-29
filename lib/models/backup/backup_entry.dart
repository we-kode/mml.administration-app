/// Folder or MP3 file of the backup folder.
class BackupEntry {
  /// The name.
  final String name;

  /// Whether it is a folder.
  final bool isFolder;

  /// Size of a file in bytes.
  final int size;

  /// Whether a file is linked to a record.
  final bool isLinked;

  /// Initializes the entry.
  const BackupEntry(
    this.name, {
    this.isFolder = false,
    this.size = 0,
    this.isLinked = false,
  });

  /// Reads the entry of the server.
  factory BackupEntry.fromJson(Map<String, dynamic> json) => BackupEntry(
    json['name'],
    isFolder: json['isFolder'],
    size: json['size'],
    isLinked: json['isLinked'],
  );
}

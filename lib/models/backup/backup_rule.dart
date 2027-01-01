import 'package:mml_admin/models/backup/backup_part.dart';
import 'package:mml_admin/types/backup/backup_part_type.dart';

/// Rule for the folders and file names of the backup.
class BackupRule {
  /// The parts of the folders from the outer to the inner one.
  final List<List<BackupPart>> folders;

  /// The parts of the file name.
  final List<BackupPart> fileName;

  /// Code of the language of the names of months and days of the week.
  final String language;

  /// Initializes the rule.
  const BackupRule({
    required this.folders,
    required this.fileName,
    required this.language,
  });

  /// Reads the rule of the server.
  factory BackupRule.fromJson(Map<String, dynamic> json) => BackupRule(
    folders: [for (var folder in json['folders']) _parts(folder)],
    fileName: _parts(json['fileName']),
    language: json['language'],
  );

  /// Whether the names contain a month or day of the week as name.
  bool get usesNames => folders
      .followedBy([fileName])
      .any(
        (parts) => parts.any(
          (part) => part.type == BackupPartType.weekday || part.name != null,
        ),
      );

  /// Returns the json for the server. Folders without parts are left out.
  Map<String, dynamic> toJson() => {
    'folders': [
      for (var folder in folders)
        if (folder.isNotEmpty) [for (var part in folder) part.toJson()],
    ],
    'fileName': [for (var part in fileName) part.toJson()],
    'language': language,
  };

  static List<BackupPart> _parts(List<dynamic> json) => [
    for (var part in json) BackupPart.fromJson(part),
  ];
}

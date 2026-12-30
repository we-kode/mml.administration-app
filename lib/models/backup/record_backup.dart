import 'package:mml_admin/types/backup/backup_file_state.dart';
import 'package:mml_admin/types/backup/record_backup_state.dart';

/// Backup of a record.
class RecordBackup {
  /// Whether the record is linked to a file or waits for its first backup.
  final bool isLinked;

  /// Path of the file or null, if it is not determined yet.
  final String? path;

  /// State of the backup.
  final RecordBackupState state;

  /// State of the file.
  final BackupFileState fileState;

  /// Code of the last error or null.
  final String? error;

  /// Date, when the file was written last, or null.
  final DateTime? writtenAt;

  /// Date of the next attempt or null.
  final DateTime? nextAttemptAt;

  /// Path of the file according to the current rule.
  final String rulePath;

  /// Whether the file has the path of the current rule.
  final bool matchesRule;

  /// Initializes the backup.
  const RecordBackup({
    required this.rulePath,
    this.isLinked = false,
    this.path,
    this.state = RecordBackupState.none,
    this.fileState = BackupFileState.linked,
    this.error,
    this.writtenAt,
    this.nextAttemptAt,
    this.matchesRule = true,
  });

  /// Reads the backup of the server.
  factory RecordBackup.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? link = json['link'];
    DateTime? date(String key) => DateTime.tryParse(link?[key] ?? '');
    return RecordBackup(
      rulePath: json['rulePath'],
      matchesRule: json['matchesRule'],
      isLinked: link != null,
      path: link?['path'],
      state: RecordBackupState.values[link?['state'] ?? 0],
      fileState: BackupFileState.values[link?['fileState'] ?? 0],
      error: link?['error'],
      writtenAt: date('writtenAt'),
      nextAttemptAt: date('nextAttemptAt'),
    );
  }
}

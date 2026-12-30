import 'package:mml_admin/types/backup/backup_target_state.dart';

/// State of the backup and what is asked for new uploads.
class BackupStatus {
  /// State of the backup folder.
  final BackupTargetState state;

  /// Whether uploads can be backed up, even if the folder is not available at
  /// the moment.
  final bool isSetUp;

  /// Size of the storage in bytes or null, if it is unknown.
  final int? totalBytes;

  /// Free space in bytes or null, if it is unknown.
  final int? freeBytes;

  /// Whether the names contain the number of the session.
  final bool usesSession;

  /// Whether the names contain the name of the session.
  final bool usesSessionName;

  /// Number of records waiting for the backup.
  final int waiting;

  /// Number of records, whose backup needs attention.
  final int problems;

  /// Whether new records wait for more than a day.
  final bool isDelayed;

  /// Initializes the state.
  const BackupStatus({
    this.state = BackupTargetState.notConfigured,
    this.isSetUp = false,
    this.totalBytes,
    this.freeBytes,
    this.usesSession = false,
    this.usesSessionName = false,
    this.waiting = 0,
    this.problems = 0,
    this.isDelayed = false,
  });

  /// Reads the state of the server. Unknown states of newer servers count as
  /// not reachable.
  factory BackupStatus.fromJson(Map<String, dynamic> json) => BackupStatus(
    state:
        BackupTargetState.values.elementAtOrNull(json['state']) ??
        BackupTargetState.unreachable,
    isSetUp: json['isSetUp'] ?? false,
    totalBytes: json['totalBytes'],
    freeBytes: json['freeBytes'],
    usesSession: json['usesSession'] ?? false,
    usesSessionName: json['usesSessionName'] ?? false,
    waiting: json['waiting'] ?? 0,
    problems: json['problems'] ?? 0,
    isDelayed: json['isDelayed'] ?? false,
  );
}

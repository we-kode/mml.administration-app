import 'package:mml_admin/types/backup/backup_link_error.dart';

/// Thrown, if a record cannot be linked to a file of the backup.
class BackupLinkException implements Exception {
  /// The reason.
  final BackupLinkError error;

  /// Initializes the exception.
  const BackupLinkException(this.error);
}

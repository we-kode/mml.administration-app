/// Reasons, why a record could not be linked to a file of the backup.
enum BackupLinkError {
  /// The path is not allowed.
  path,

  /// The file does not exist.
  notFound,

  /// The path is used already.
  conflict,

  /// The backup folder is not reachable.
  unreachable,

  /// Any other error.
  failed,
}

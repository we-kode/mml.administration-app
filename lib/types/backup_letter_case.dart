/// Letter cases of the values in names of the backup.
enum BackupLetterCase {
  /// The value is not changed.
  original('Original'),

  /// Upper case.
  upper('Upper'),

  /// Lower case.
  lower('Lower');

  /// Name used by the server.
  final String key;

  const BackupLetterCase(this.key);
}

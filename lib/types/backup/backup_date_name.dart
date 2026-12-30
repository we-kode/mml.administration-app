/// Lengths of the names of months and days of the week.
enum BackupDateName {
  /// The abbreviated name.
  short('Short'),

  /// The full name.
  long('Long');

  /// Name used by the server.
  final String key;

  const BackupDateName(this.key);
}

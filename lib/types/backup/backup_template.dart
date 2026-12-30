/// Examples of rules for the names of the backup, which are changed freely
/// afterwards.
enum BackupTemplate {
  /// One folder per day.
  day,

  /// A folder per day with a folder per session.
  sessions,

  /// One folder per session.
  session,

  /// One folder per day, four-digit years and spaces as separators.
  spaces,
}

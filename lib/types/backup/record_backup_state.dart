/// States of the backup of a record in the order of the server.
enum RecordBackupState {
  /// The record is not backed up.
  none,

  /// The file is up to date.
  saved,

  /// The file is written soon.
  waiting,

  /// The backup needs attention.
  problem;

  /// All states in the order they are offered in filters.
  static const List<RecordBackupState> options = [
    saved,
    waiting,
    problem,
    none,
  ];
}

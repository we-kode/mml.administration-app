/// States of the file of a record in the backup in the order of the server.
enum BackupFileState {
  /// The file follows the changes of the record.
  linked,

  /// The file was changed outside of MML.
  changed,

  /// The file was deleted or moved outside of MML.
  missing,
}

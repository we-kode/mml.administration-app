/// States of the backup folder in the order of the server.
enum BackupTargetState {
  /// No backup folder is mounted.
  notConfigured,

  /// The folder is mounted, but not connected yet.
  notConnected,

  /// The folder can be used.
  connected,

  /// The folder does not answer.
  unreachable,

  /// Another drive than the connected one is mounted.
  otherFolder,

  /// The server may not read or write in the folder.
  accessDenied,

  /// The folder has no free space.
  diskFull,
}

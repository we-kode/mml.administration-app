/// Kind of an inline status, which chooses its icon and color.
enum InlineStatusKind {
  /// Something succeeded.
  success,

  /// Something needs attention, but did not fail.
  warning,

  /// Something failed.
  error,

  /// A neutral note.
  info,
}

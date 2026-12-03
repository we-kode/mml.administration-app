/// Dimensions the plays of a top list are grouped by. The name is sent to the
/// server.
enum StatisticsDimension {
  /// Records.
  record,

  /// Artists of the records.
  artist,

  /// Albums of the records.
  album,

  /// Genres of the records.
  genre,

  /// Languages of the records.
  language,

  /// Livestreams.
  livestream,

  /// Records with a similar title.
  titleGroup,
}

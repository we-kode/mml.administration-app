/// Types of the parts, of which the folder and file names of the backup are
/// composed. The names are used by the server.
enum BackupPartType {
  /// Fixed text.
  text('Text'),

  /// Year of the record.
  year('Year'),

  /// Month of the record as number or name.
  month('Month'),

  /// Day of the month of the record.
  day('Day'),

  /// Name of the day of the week of the record.
  weekday('Weekday'),

  /// Number of the session of the day.
  session('Session'),

  /// Name of the session.
  sessionName('SessionName'),

  /// Track number.
  trackNumber('TrackNumber'),

  /// Genre.
  genre('Genre'),

  /// Title.
  title('Title'),

  /// Artist.
  artist('Artist'),

  /// Album.
  album('Album'),

  /// Language.
  language('Language'),

  /// Name of the uploaded file.
  fileName('FileName');

  /// Name used by the server.
  final String key;

  const BackupPartType(this.key);

  /// Whether the value is a text of the record, whose spelling can be changed.
  bool get isText => switch (this) {
    sessionName ||
    genre ||
    title ||
    artist ||
    album ||
    language ||
    fileName => true,
    _ => false,
  };

  /// Whether the value may be missing.
  bool get isOptional => isText || this == session || this == trackNumber;
}

import 'dart:typed_data';

/// Metadata entered for a file to upload, which replace its tags.
class UploadTags {
  /// Title or null, if the server creates it.
  final String? title;

  /// Artist or null.
  final String? artist;

  /// Album or null.
  final String? album;

  /// Genre or null.
  final String? genre;

  /// Languages or null.
  final String? language;

  /// Track number.
  final int trackNumber;

  /// Day of the record.
  final DateTime date;

  /// Id of a cover of the cover library or null.
  final String? coverId;

  /// New cover or null.
  final Uint8List? image;

  /// Initializes the metadata.
  const UploadTags({
    this.title,
    this.artist,
    this.album,
    this.genre,
    this.language,
    required this.trackNumber,
    required this.date,
    this.coverId,
    this.image,
  });

  /// Converts the metadata without the new cover to a json object/map.
  Map<String, dynamic> toJson() => {
    'title': title,
    'artist': artist,
    'album': album,
    'genre': genre,
    'language': language,
    'trackNumber': trackNumber,
    'date': date.toIso8601String().substring(0, 10),
    'coverId': coverId,
  };
}

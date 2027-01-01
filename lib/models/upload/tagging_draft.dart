import 'package:mml_admin/models/upload/tagging_cover.dart';

/// Values of the form of a raw file.
class TaggingDraft {
  /// Track number or null.
  int? trackNumber;

  /// Title or null.
  String? title;

  /// Artist or null.
  String? artist;

  /// Album or null.
  String? album;

  /// Genre or null.
  String? genre;

  /// Languages or null.
  String? language;

  /// Cover or null.
  TaggingCover? cover;

  /// Initializes the values.
  TaggingDraft({
    this.trackNumber,
    this.title,
    this.artist,
    this.album,
    this.genre,
    this.language,
    this.cover,
  });

  /// Whether the [other] values are the same. An empty text is no value.
  bool sameAs(TaggingDraft other) =>
      trackNumber == other.trackNumber &&
      (title ?? '') == (other.title ?? '') &&
      (artist ?? '') == (other.artist ?? '') &&
      (album ?? '') == (other.album ?? '') &&
      (genre ?? '') == (other.genre ?? '') &&
      (language ?? '') == (other.language ?? '') &&
      cover == other.cover;

  /// Returns a copy of the values.
  TaggingDraft copy() => TaggingDraft(
    trackNumber: trackNumber,
    title: title,
    artist: artist,
    album: album,
    genre: genre,
    language: language,
    cover: cover,
  );
}

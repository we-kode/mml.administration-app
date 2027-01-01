import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:mml_admin/models/records/record_validation.dart';

/// Tags of an audio file, which are validated before its upload.
class AudioTags {
  /// Title or null.
  final String? title;

  /// Artist or null.
  final String? artist;

  /// Album or null.
  final String? album;

  /// Genre or null.
  final String? genre;

  /// Language or null.
  final String? language;

  /// Track number or null.
  final int? track;

  /// Whether the file contains a cover.
  final bool hasCover;

  /// Keys of the [RecordValidationKeys], which the app cannot read in the
  /// format of the file. The server checks them.
  final Set<String> unreadable;

  /// Initializes the tags.
  const AudioTags({
    this.title,
    this.artist,
    this.album,
    this.genre,
    this.language,
    this.track,
    this.hasCover = false,
    this.unreadable = const {},
  });

  /// Reads the tags of the [file]. Throws, if it is no audio file of a known
  /// format.
  factory AudioTags.read(File file) => switch (readAllMetadata(file)) {
    Mp3Metadata tags => AudioTags(
      title: tags.songName,
      artist: tags.leadPerformer,
      album: tags.album,
      genre: tags.genres.firstOrNull,
      language: tags.languages,
      track: tags.trackNumber,
      hasCover: tags.pictures.isNotEmpty,
    ),
    Mp4Metadata tags => AudioTags(
      title: tags.title,
      artist: tags.artist,
      album: tags.album,
      genre: tags.genre,
      track: tags.trackNumber,
      hasCover: tags.picture != null,
      unreadable: const {RecordValidationKeys.language},
    ),
    VorbisMetadata tags => AudioTags(
      title: tags.title.firstOrNull,
      artist: tags.artist.firstOrNull,
      album: tags.album.firstOrNull,
      genre: tags.genres.firstOrNull,
      language: tags.language.firstOrNull,
      track: tags.trackNumber.firstOrNull,
      hasCover: tags.pictures.isNotEmpty,
    ),
    RiffMetadata tags => AudioTags(
      title: tags.title,
      artist: tags.artist,
      album: tags.album,
      genre: tags.genre,
      track: tags.trackNumber,
      hasCover: tags.pictures.isNotEmpty,
      unreadable: {
        RecordValidationKeys.language,
        if (tags.trackNumber == null) RecordValidationKeys.number,
      },
    ),
    ApeMetadata tags => AudioTags(
      title: tags.title,
      artist: tags.artist,
      album: tags.album,
      genre: tags.genres.firstOrNull,
      language: tags.language.firstOrNull,
      track: tags.trackNumber,
      hasCover: tags.pictures.isNotEmpty,
    ),
  };
}

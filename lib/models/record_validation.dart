import 'dart:io';

import 'package:id3tag/id3tag.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/extensions/flag.dart';
import 'package:mml_admin/models/upload_defaults.dart';
import 'package:mml_admin/types/record_validation_state.dart';

part 'record_validation.g.dart';

/// Record validation model that holds all information of a record validation setting.
@JsonSerializable(includeIfNull: false, explicitToJson: true)
class RecordValidation {
  /// Is language tag required to be set?.
  RecordValidationState? validateLanguage;

  /// Is title tag required to be set?.
  RecordValidationState? validateTitle;

  /// Is artist tag required to be set?.
  RecordValidationState? validateArtist;

  /// Is track number tag required to be set?.
  RecordValidationState? validateTrackNumber;

  /// Is at least one cover required to be set?.
  RecordValidationState? validateCover;

  /// Is album tag required to be set?.
  RecordValidationState? validateAlbum;

  /// List of acceptable albums.
  String? albums;

  /// Is genre tag required to be set?.
  RecordValidationState? validateGenre;

  /// List of acceptable genres.
  String? genres;

  /// Template Regex of file name. Default is everything accepted.
  String? fileNameTemplate;

  List<String> validationErrors = List.empty(growable: true);

  /// Creates a new record validation instance with the given values.
  RecordValidation({
    this.validateLanguage,
    this.validateTitle,
    this.validateTrackNumber,
    this.validateArtist,
    this.validateCover,
    this.validateAlbum,
    this.albums,
    this.validateGenre,
    this.genres,
    this.fileNameTemplate,
  });

  /// Converts a json object/map to the record validation model.
  factory RecordValidation.fromJson(Map<String, dynamic> json) =>
      _$RecordValidationFromJson(json);

  /// Converts the current record validation model to a json object/map.
  Map<String, dynamic> toJson() => _$RecordValidationToJson(this);

  /// Assigns the new filter [value] to the [ID3TagFilters] identifier.
  void operator []=(String identifier, RecordValidationState value) {
    switch (identifier) {
      case RecordValidationKeys.artist:
        validateArtist = value;
        break;
      case RecordValidationKeys.genre:
        validateGenre = value;
        break;
      case RecordValidationKeys.album:
        validateAlbum = value;
        break;
      case RecordValidationKeys.language:
        validateLanguage = value;
        break;
      case RecordValidationKeys.title:
        validateTitle = value;
        break;
      case RecordValidationKeys.number:
        validateTrackNumber = value;
        break;
      case RecordValidationKeys.cover:
        validateCover = value;
        break;
    }
  }

  /// Returns the saved values of the [ID3TagFilters] identifier.
  RecordValidationState operator [](String identifier) {
    switch (identifier) {
      case RecordValidationKeys.artist:
        return validateArtist ?? RecordValidationState.doNotValidate;
      case RecordValidationKeys.genre:
        return validateGenre ?? RecordValidationState.doNotValidate;
      case RecordValidationKeys.album:
        return validateAlbum ?? RecordValidationState.doNotValidate;
      case RecordValidationKeys.language:
        return validateLanguage ?? RecordValidationState.doNotValidate;
      case RecordValidationKeys.title:
        return validateTitle ?? RecordValidationState.doNotValidate;
      case RecordValidationKeys.number:
        return validateTrackNumber ?? RecordValidationState.doNotValidate;
      case RecordValidationKeys.cover:
        return validateCover ?? RecordValidationState.doNotValidate;
      default:
        return RecordValidationState.doNotValidate;
    }
  }

  /// Returns the error of the [value] of the property [key] or null, if it is
  /// valid. The value is the text of the tag, for the cover its name. A track
  /// number of 0 counts as missing.
  String? errorOf(String key, String? value) {
    var state = this[key];
    var text = value?.trim() ?? '';
    if (state == RecordValidationState.doNotValidate) {
      return null;
    }

    if (text.isEmpty || (key == RecordValidationKeys.number && text == '0')) {
      return state == RecordValidationState.required ? _missing[key] : null;
    }

    return switch (key) {
      RecordValidationKeys.album when !_accepts(albums, text) =>
        RecordValidationErrors.albums,
      RecordValidationKeys.genre when !_accepts(genres, text) =>
        RecordValidationErrors.genres,
      RecordValidationKeys.language
          when state == RecordValidationState.validate && !_isKnown(text) =>
        RecordValidationErrors.language,
      _ => null,
    };
  }

  /// Validates the tags of the [file] and its [fileName] and keeps the errors
  /// in [validationErrors]. [defaults] tells, which missing tags the server
  /// adds after the upload; it is only asked, if the title or the cover is
  /// missing although required.
  ///
  /// Returns true, if all required properties matches.
  Future<bool> isValid(
    String fileName,
    File file, {
    Future<UploadDefaults> Function(
      String? genre,
      String? artist,
      String? album,
    )?
    defaults,
  }) async {
    final metadata = ID3TagReader(file).readTagSync();
    String? frame(String name) => metadata.frames
        .where((element) => element.frameName == name)
        .whereType<TextInformation>()
        .firstOrNull
        ?.value;
    final genre = frame('TCON');

    validationErrors = [
      ?errorOf(RecordValidationKeys.language, frame('TLAN')),
      ?errorOf(RecordValidationKeys.title, metadata.title),
      ?errorOf(RecordValidationKeys.number, metadata.track),
      ?errorOf(
        RecordValidationKeys.cover,
        metadata.pictures.isEmpty ? null : 'cover',
      ),
      ?errorOf(RecordValidationKeys.artist, metadata.artist),
      ?errorOf(RecordValidationKeys.album, metadata.album),
      ?errorOf(RecordValidationKeys.genre, genre),
      if (!RegExp(fileNameTemplate ?? '.*').hasMatch(fileName))
        RecordValidationErrors.filename,
    ];
    await _removeDefaults(defaults, genre, metadata.artist, metadata.album);
    return validationErrors.isEmpty;
  }

  Future<void> _removeDefaults(
    Future<UploadDefaults> Function(
      String? genre,
      String? artist,
      String? album,
    )?
    defaults,
    String? genre,
    String? artist,
    String? album,
  ) async {
    const added = {RecordValidationErrors.title, RecordValidationErrors.cover};
    if (defaults == null ||
        validationErrors.isEmpty ||
        !added.containsAll(validationErrors)) {
      return;
    }

    var known = await defaults(genre, artist, album);
    validationErrors.removeWhere(
      (error) =>
          error == RecordValidationErrors.title ? known.title : known.cover,
    );
  }

  /// Returns the single names of an accepted list like [genres].
  static List<String> namesOf(String? accepted) => [
    for (var name in (accepted ?? '').split(','))
      if (name.trim().isNotEmpty) name.trim(),
  ];

  static bool _accepts(String? accepted, String value) {
    var names = namesOf(accepted);
    return names.isEmpty ||
        names.any((name) => name.toLowerCase() == value.toLowerCase());
  }

  static bool _isKnown(String language) {
    var flags = language.asFlag();
    return flags.isNotEmpty && !flags.contains('🏁');
  }

  static const Map<String, String> _missing = {
    RecordValidationKeys.language: RecordValidationErrors.language,
    RecordValidationKeys.title: RecordValidationErrors.title,
    RecordValidationKeys.number: RecordValidationErrors.number,
    RecordValidationKeys.cover: RecordValidationErrors.cover,
    RecordValidationKeys.artist: RecordValidationErrors.artist,
    RecordValidationKeys.album: RecordValidationErrors.album,
    RecordValidationKeys.genre: RecordValidationErrors.genre,
  };
}

/// Holds the identifiers on which records can be validated.
abstract class RecordValidationKeys {
  /// Artists tag identifier.
  static const String language = "language";

  /// Albums tag identifier.
  static const String album = "album";

  /// Genres tag identifier.
  static const String genre = "genre";

  /// Artist tag identifier.
  static const String artist = "artist";

  /// Title tag identifier.
  static const String title = "title";

  /// Number tag identifier.
  static const String number = "number";

  /// Cover tag identifier.
  static const String cover = "cover";
}

/// Holds the identifiers of Errors, which can occur on validation.
abstract class RecordValidationErrors {
  /// Langae tag identifier.
  static const String language = "uploadInvalidLanguage";

  /// Albums tag identifier.
  static const String album = "uploadInvalidAlbum";
  static const String albums = "uploadInvalidAlbums";

  /// Genres tag identifier.
  static const String genre = "uploadInvalidGenre";
  static const String genres = "uploadInvalidGenres";

  /// Artist tag identifier.
  static const String artist = "uploadInvalidArtist";

  /// Title tag identifier.
  static const String title = "uploadInvalidTitle";

  /// Number tag identifier.
  static const String number = "uploadInvalidNumber";

  /// Cover tag identifier.
  static const String cover = "uploadInvalidCover";

  /// Filename tag identifier
  static const String filename = "uploadInvalidFilenameFormat";
}

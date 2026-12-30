import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/upload/upload_defaults.dart';
import 'package:mml_admin/types/records/record_validation_state.dart';

/// Returns an MP3 file with the text [frames] as ID3v2.3 tag.
Uint8List _mp3(Map<String, String> frames) {
  var content = BytesBuilder();
  for (var entry in frames.entries) {
    var text = [3, ...utf8.encode(entry.value)];
    content
      ..add(ascii.encode(entry.key))
      ..add([0, 0, text.length >> 8, text.length & 0xff, 0, 0])
      ..add(text);
  }
  var length = content.length;
  return (BytesBuilder()
        ..add(ascii.encode('ID3'))
        ..add([3, 0, 0, 0, 0, length >> 7 & 0x7f, length & 0x7f])
        ..add(content.takeBytes()))
      .takeBytes();
}

void main() {
  const validate = RecordValidationState.validate;
  const required = RecordValidationState.required;

  test('without settings every value is valid', () {
    var validation = RecordValidation();

    expect(validation.errorOf(RecordValidationKeys.genre, null), isNull);
    expect(validation.errorOf(RecordValidationKeys.genre, 'Any'), isNull);
  });

  test('required values must be set', () {
    var validation = RecordValidation(
      validateArtist: required,
      validateTrackNumber: required,
      validateLanguage: required,
      validateCover: required,
    );

    expect(
      validation.errorOf(RecordValidationKeys.artist, ' '),
      RecordValidationErrors.artist,
    );
    expect(
      validation.errorOf(RecordValidationKeys.number, '0'),
      RecordValidationErrors.number,
    );
    expect(validation.errorOf(RecordValidationKeys.number, '3'), isNull);
    expect(
      validation.errorOf(RecordValidationKeys.language, null),
      RecordValidationErrors.language,
    );
    expect(
      validation.errorOf(RecordValidationKeys.cover, null),
      RecordValidationErrors.cover,
    );
    expect(validation.errorOf(RecordValidationKeys.cover, 'cover'), isNull);
  });

  test('validated values may be missing but not wrong', () {
    var validation = RecordValidation(
      validateGenre: validate,
      genres: 'Sermon, Song',
      validateLanguage: validate,
    );

    expect(validation.errorOf(RecordValidationKeys.genre, null), isNull);
    expect(validation.errorOf(RecordValidationKeys.genre, 'song'), isNull);
    expect(
      validation.errorOf(RecordValidationKeys.genre, 'Other'),
      RecordValidationErrors.genres,
    );
    expect(validation.errorOf(RecordValidationKeys.language, 'de'), isNull);
    expect(
      validation.errorOf(RecordValidationKeys.language, 'xyz'),
      RecordValidationErrors.language,
    );
  });

  test('an emptied list accepts every value', () {
    var validation = RecordValidation(validateAlbum: required, albums: '');

    expect(validation.errorOf(RecordValidationKeys.album, 'Any'), isNull);
    expect(
      validation.errorOf(RecordValidationKeys.album, ''),
      RecordValidationErrors.album,
    );
  });

  group('files', () {
    late Directory folder;

    setUp(() async => folder = await Directory.systemTemp.createTemp('mml_v_'));
    tearDown(() => folder.delete(recursive: true));

    Future<File> file(Map<String, String> frames) =>
        File('${folder.path}/a.mp3').writeAsBytes(_mp3(frames));

    test('are validated by their tags', () async {
      var validation = RecordValidation(
        validateTitle: required,
        validateGenre: required,
        genres: 'Song',
        validateAlbum: required,
      );

      expect(
        await validation.isValid(
          'a.mp3',
          await file({'TIT2': 'Title', 'TCON': 'Song', 'TALB': 'Album'}),
        ),
        isTrue,
        reason: '${validation.validationErrors}',
      );
      expect(
        await validation.isValid('a.mp3', await file({'TCON': 'Other'})),
        isFalse,
      );
      expect(validation.validationErrors, [
        RecordValidationErrors.title,
        RecordValidationErrors.album,
        RecordValidationErrors.genres,
      ]);
    });

    test('may miss tags the server adds', () async {
      var validation = RecordValidation(
        validateTitle: required,
        validateCover: required,
      );
      var tags = await file({'TCON': 'Song', 'TPE1': 'Choir'});
      var asked = <(String?, String?, String?)>[];
      Future<bool> isValid(UploadDefaults defaults) => validation.isValid(
        'a.mp3',
        tags,
        defaults: (genre, artist, album) async {
          asked.add((genre, artist, album));
          return defaults;
        },
      );

      expect(
        await isValid(const UploadDefaults(cover: true, title: true)),
        isTrue,
      );
      expect(asked, [('Song', 'Choir', null)]);
      expect(await isValid(const UploadDefaults(title: true)), isFalse);
      expect(validation.validationErrors, [RecordValidationErrors.cover]);
    });

    test('with other errors do not ask the server', () async {
      var validation = RecordValidation(
        validateTitle: required,
        validateArtist: required,
      );

      expect(
        await validation.isValid(
          'a.mp3',
          await file({'TCON': 'Song'}),
          defaults: (_, _, _) => throw StateError('asked'),
        ),
        isFalse,
      );
    });
  });
}

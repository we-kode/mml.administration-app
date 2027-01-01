import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/records/record_validation.dart';
import 'package:mml_admin/models/upload/audio_tags.dart';
import 'package:mml_admin/types/records/record_validation_state.dart';

/// Returns a chunk of a RIFF file.
List<int> _chunk(String id, List<int> data) => [
  ...ascii.encode(id),
  ...(ByteData(
    4,
  )..setUint32(0, data.length, Endian.little)).buffer.asUint8List(),
  ...data,
  if (data.length.isOdd) 0,
];

/// Returns a silent WAV file with the tags of its INFO list.
List<int> _wav(Map<String, String> info) {
  var format = ByteData(16)
    ..setUint16(0, 1, Endian.little)
    ..setUint16(2, 1, Endian.little)
    ..setUint32(4, 8000, Endian.little)
    ..setUint32(8, 16000, Endian.little)
    ..setUint16(12, 2, Endian.little)
    ..setUint16(14, 16, Endian.little);
  return _chunk('RIFF', [
    ...ascii.encode('WAVE'),
    ..._chunk('fmt ', format.buffer.asUint8List()),
    ..._chunk('LIST', [
      ...ascii.encode('INFO'),
      for (var entry in info.entries)
        ..._chunk(entry.key, [...ascii.encode(entry.value), 0]),
    ]),
    ..._chunk('data', List.filled(1600, 0)),
  ]);
}

/// Returns a frame of an ID3v2.3 tag.
List<int> _frame(String id, String text) => [
  ...ascii.encode(id),
  0,
  0,
  0,
  text.length + 1,
  0,
  0,
  0,
  ...latin1.encode(text),
];

/// Returns a silent MP3 file with the frames.
List<int> _mp3(Map<String, String> frames) {
  var content = [
    for (var entry in frames.entries) ..._frame(entry.key, entry.value),
  ];
  return [
    ...ascii.encode('ID3'),
    3,
    0,
    0,
    0,
    0,
    content.length >> 7,
    content.length & 0x7F,
    ...content,
    for (var i = 0; i < 10; i++) ...[
      0xFF,
      0xFB,
      0x90,
      0x64,
      ...List.filled(413, 0),
    ],
  ];
}

void main() {
  late Directory folder;

  setUp(() async => folder = await Directory.systemTemp.createTemp('mml_tags'));

  tearDown(() => folder.delete(recursive: true));

  File file(String name, List<int> content) =>
      File('${folder.path}/$name')..writeAsBytesSync(content);

  test('reads the artist and the language of MP3 files', () {
    var tags = AudioTags.read(
      file(
        'a.mp3',
        _mp3({
          'TIT2': 'Title',
          'TPE1': 'Choir',
          'TPE2': 'Album artist',
          'TALB': 'Album',
          'TCON': 'Song',
          'TLAN': 'deutsch',
          'TRCK': '03/12',
        }),
      ),
    );

    expect(tags.title, 'Title');
    expect(tags.artist, 'Choir');
    expect(tags.album, 'Album');
    expect(tags.genre, 'Song');
    expect(tags.language, 'deutsch');
    expect(tags.track, 3);
    expect(tags.hasCover, isFalse);
    expect(tags.unreadable, isEmpty);
  });

  test(
    'leaves tags, which it cannot read in WAV files, to the server',
    () async {
      var wav = file('a.wav', _wav({'INAM': 'Title', 'IART': 'Choir'}));
      var validation = RecordValidation(
        validateLanguage: RecordValidationState.required,
        validateTrackNumber: RecordValidationState.required,
        validateTitle: RecordValidationState.required,
        validateGenre: RecordValidationState.required,
      );

      expect(await validation.isValid('a.wav', wav), isFalse);

      expect(validation.validationErrors, [RecordValidationErrors.genre]);
    },
  );

  test('other files are no audio files', () {
    expect(
      () => AudioTags.read(file('a.mp3', ascii.encode('text' * 100))),
      throwsException,
    );
  });
}

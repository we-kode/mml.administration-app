import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/extensions/common/flag.dart';
import 'package:mml_admin/models/records/record_language.dart';
import 'package:mml_admin/types/records/record_languages.dart';

void main() {
  test('contains unique languages', () {
    final names = [
      for (final language in recordLanguages) ...{
        language.code,
        language.de.toLowerCase(),
        language.en.toLowerCase(),
        language.ru.toLowerCase(),
        language.uk.toLowerCase(),
        ...language.aliases.map((name) => name.toLowerCase()),
      },
    ];

    expect(recordLanguages, hasLength(152));
    expect(names.toSet(), hasLength(names.length));
  });

  test('parses names and codes with every separator', () {
    for (final text in [
      'Deutsch/Russisch',
      'german; RUSSIAN',
      'немецкий,русский',
      'Німецька / Російська',
      'de/ru',
    ]) {
      expect(RecordLanguage.parse(text).map((language) => language.code), [
        'de',
        'ru',
      ], reason: text);
    }
    expect(RecordLanguage.parse(null), isEmpty);
    expect(RecordLanguage.parse(' / '), isEmpty);
  });

  test('shows flags, codes without a country and unsupported languages', () {
    expect('Deutsch/Englisch'.asFlag(), ['🇩🇪', '🇬🇧']);
    expect('Tschechisch'.asFlag(), ['🇨🇿']);
    expect('Kyrgyz/Kinyarwanda'.asFlag(), ['🇰🇬', '🇷🇼']);
    expect('Tatarisch'.asFlag(), ['TT']);
    expect('Unbekannt'.asFlag(), ['🏁']);
    expect('Klingon'.asFlag(), ['🏁']);
    expect(''.asFlag(), isEmpty);
    expect(null.asFlag(), isEmpty);
    for (final text in ['Musik', 'Music', 'Музыка', 'Instrumental', 'zxx']) {
      expect(text.asFlag(), ['🎻'], reason: text);
    }
  });

  test('shows all codes with the same symbols on Windows', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    expect('Ungarisch/Udmurtisch/Musik'.asFlag(), ['🇭🇺', '🇺🇩🇲', '🎻']);
  });

  test('returns the names in the language of the app', () {
    expect(RecordLanguage.namesOf('Deutsch/Russisch', 'en'), 'German/Russian');
    expect(RecordLanguage.namesOf('German', 'uk'), 'Німецька');
    expect(RecordLanguage.namesOf('Instrumental', 'de'), 'Musik');
    expect(RecordLanguage.namesOf('Musik', 'en'), 'Music');
    expect(RecordLanguage.namesOf('Klingon', 'ru'), 'Klingon');
  });

  test('stores names known by older apps', () {
    expect(
      RecordLanguage.format(RecordLanguage.parse('german;Instrumental')),
      'Deutsch/Musik',
    );
    expect(RecordLanguage.format([]), isNull);
  });
}

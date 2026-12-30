import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/extensions/library/library_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/library/artist.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/models/library/genre.dart';
import 'package:mml_admin/models/library/library_entry.dart';

void main() {
  test('the usage names every area with its number', () {
    var locales = lookupAppLocalizations(const Locale('de'));

    expect(
      locales.entryUsage(
        LibraryEntry(
          id: 'a',
          name: 'Ansprache',
          records: 8,
          shareRules: 2,
          ai: true,
          bitrate: 90,
          uploadValidation: true,
        ),
      ),
      '8 Aufnahmen · 2 Freigaberegeln · 1 KI-Einstellung · 1 Bitrate · '
      '1 MP3-Tag Validierung',
    );
    expect(
      locales.entryUsage(LibraryEntry(id: 'b', name: 'Neu')),
      'Nicht zugeordnet',
    );
  });

  test('the usage of a cover names what it is the default of', () {
    var locales = lookupAppLocalizations(const Locale('de'));

    expect(
      locales.coverUsage(
        Cover(
          records: 12,
          genres: [
            Genre(name: 'Lied'),
            Genre(name: 'Chor'),
          ],
          artists: [Artist(name: 'Jugendchor')],
        ),
      ),
      '12 Aufnahmen · Standard für 2 Genres, 1 Interpret',
    );
    expect(locales.coverUsage(Cover()), 'Nicht zugeordnet');
  });
}

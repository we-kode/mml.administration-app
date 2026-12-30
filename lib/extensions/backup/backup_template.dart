import 'package:mml_admin/extensions/backup/backup_display.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/backup_part.dart';
import 'package:mml_admin/models/backup/backup_rule.dart';
import 'package:mml_admin/types/backup/backup_part_type.dart';
import 'package:mml_admin/types/backup/backup_template.dart';

const List<BackupPart> _date = [
  BackupPart(BackupPartType.year, digits: 2),
  BackupPart(BackupPartType.month, digits: 2),
  BackupPart(BackupPartType.day, digits: 2),
];

const List<BackupPart> _longDate = [
  BackupPart(BackupPartType.year, digits: 4),
  BackupPart(BackupPartType.month, digits: 2),
  BackupPart(BackupPartType.day, digits: 2),
];

const BackupPart _track = BackupPart(BackupPartType.trackNumber, digits: 3);

const BackupPart _genre = BackupPart(BackupPartType.genre);

/// Name and rule of a [BackupTemplate].
extension BackupTemplateDisplay on BackupTemplate {
  /// Returns the translated name.
  String label(AppLocalizations locales) => switch (this) {
    BackupTemplate.day => locales.backupTemplateDay,
    BackupTemplate.sessions => locales.backupTemplateSessions,
    BackupTemplate.session => locales.backupTemplateSession,
    BackupTemplate.spaces => locales.backupTemplateSpaces,
  };

  /// Returns the path of an example.
  String example(AppLocalizations locales) {
    String name(List<BackupPart> parts) => [
      for (var part in parts)
        part.text ?? part.example(locales) ?? part.type.label(locales),
    ].join();
    var rule = this.rule(locales.localeName);
    return '${[...rule.folders, rule.fileName].map(name).join('/')}.mp3';
  }

  /// Returns the rule with names in the [language].
  BackupRule rule(String language) => BackupRule(
    folders: switch (this) {
      BackupTemplate.day => const [_date],
      BackupTemplate.sessions => const [
        _date,
        [BackupPart(BackupPartType.session)],
      ],
      BackupTemplate.session => const [
        [..._date, BackupPart(BackupPartType.session, digits: 2)],
      ],
      BackupTemplate.spaces => const [_longDate],
    },
    fileName: this == BackupTemplate.spaces
        ? const [
            ..._longDate,
            BackupPart.text(' '),
            _track,
            BackupPart.text(' '),
            _genre,
          ]
        : const [
            ..._date,
            BackupPart.text('-'),
            _track,
            BackupPart.text('_'),
            _genre,
          ],
    language: language,
  );
}

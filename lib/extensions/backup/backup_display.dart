import 'package:intl/intl.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/backup_part.dart';
import 'package:mml_admin/types/backup/backup_date_name.dart';
import 'package:mml_admin/types/backup/backup_letter_case.dart';
import 'package:mml_admin/types/backup/backup_link_error.dart';
import 'package:mml_admin/types/backup/backup_part_type.dart';
import 'package:mml_admin/types/backup/backup_target_state.dart';
import 'package:mml_admin/types/backup/record_backup_state.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';

/// Translated name of a [BackupPartType].
extension BackupPartTypeDisplay on BackupPartType {
  /// Returns the translated name.
  String label(AppLocalizations locales) => switch (this) {
    BackupPartType.text => locales.backupPartText,
    BackupPartType.year => locales.backupPartYear,
    BackupPartType.month => locales.backupPartMonth,
    BackupPartType.day => locales.backupPartDay,
    BackupPartType.weekday => locales.backupPartWeekday,
    BackupPartType.session => locales.backupSession,
    BackupPartType.sessionName => locales.backupSessionName,
    BackupPartType.trackNumber => locales.trackNumber,
    BackupPartType.genre => locales.genre,
    BackupPartType.title => locales.title,
    BackupPartType.artist => locales.artist,
    BackupPartType.album => locales.album,
    BackupPartType.language => locales.language,
    BackupPartType.fileName => locales.backupPartFileName,
  };
}

/// Example of a [BackupPart] in the rule.
extension BackupPartDisplay on BackupPart {
  /// Date of the examples. Its day and month have one digit, so the formats
  /// with and without leading zero differ, and so do the short and the full
  /// name of the month.
  static final DateTime sampleDate = DateTime(DateTime.now().year, 8, 4);

  /// Number of the session of the examples.
  static const int sampleSession = 2;

  /// Track number of the examples.
  static const int sampleTrack = 6;

  /// Returns the text of the chip: the name with an example of its format.
  String label(AppLocalizations locales) {
    if (type == BackupPartType.text) {
      return text == ' ' ? locales.backupAddSpace : '„$text“';
    }

    var example = this.example(locales);
    var name = type.label(locales);
    return example == null ? name : '$name $example';
  }

  /// Returns an example of the format or null, if the part has none.
  String? example(AppLocalizations locales) {
    return switch (type) {
      BackupPartType.year =>
        digits == 2 ? _number(sampleDate.year % 100) : '${sampleDate.year}',
      BackupPartType.month when name != null => DateFormat(
        name == BackupDateName.short ? 'LLL' : 'LLLL',
        locales.localeName,
      ).format(sampleDate),
      BackupPartType.month => _number(sampleDate.month),
      BackupPartType.day => _number(sampleDate.day),
      BackupPartType.weekday => DateFormat(
        name == BackupDateName.short ? 'ccc' : 'cccc',
        locales.localeName,
      ).format(sampleDate),
      BackupPartType.session => _number(sampleSession),
      BackupPartType.trackNumber => _number(sampleTrack),
      _ => null,
    };
  }

  String _number(int value) => '$value'.padLeft(digits ?? 1, '0');
}

/// Translated name of a [BackupLetterCase].
extension BackupLetterCaseDisplay on BackupLetterCase {
  /// Returns the translated name.
  String label(AppLocalizations locales) => switch (this) {
    BackupLetterCase.original => locales.backupCaseOriginal,
    BackupLetterCase.upper => locales.backupCaseUpper,
    BackupLetterCase.lower => locales.backupCaseLower,
  };
}

/// Translated name of a [RecordBackupState].
extension RecordBackupStateDisplay on RecordBackupState {
  /// Returns the translated name.
  String label(AppLocalizations locales) => switch (this) {
    RecordBackupState.none => locales.backupStateNone,
    RecordBackupState.saved => locales.backupStateSaved,
    RecordBackupState.waiting => locales.backupStateWaiting,
    RecordBackupState.problem => locales.backupStateProblem,
  };
}

/// Message of a [BackupLinkError].
extension BackupLinkErrorDisplay on BackupLinkError {
  /// Returns the translated message.
  String message(AppLocalizations locales) => switch (this) {
    BackupLinkError.path => locales.backupErrorPath,
    BackupLinkError.notFound => locales.backupErrorNotFound,
    BackupLinkError.conflict => locales.backupErrorConflict,
    BackupLinkError.unreachable => locales.backupErrorUnreachable,
    BackupLinkError.failed => locales.backupErrorFailed,
  };
}

/// Returns the message of the [code] of the server, why a file could not be
/// backed up.
String backupErrorMessage(AppLocalizations locales, String code) =>
    switch (code) {
      'DISK_FULL' => locales.backupStateDiskFull,
      'ACCESS_DENIED' => locales.backupStateAccessDenied,
      'UNREACHABLE' => locales.backupErrorUnreachable,
      'SOURCE_MISSING' => locales.backupErrorSource,
      _ => locales.backupErrorFailed,
    };

/// Message and kind of a [BackupTargetState].
extension BackupTargetStateDisplay on BackupTargetState {
  /// Returns the translated message.
  String message(AppLocalizations locales) => switch (this) {
    BackupTargetState.notConfigured => locales.backupStateNotConfigured,
    BackupTargetState.notConnected => locales.backupStateNotConnected,
    BackupTargetState.connected => locales.backupStateConnected,
    BackupTargetState.unreachable => locales.backupStateUnreachable,
    BackupTargetState.otherFolder => locales.backupStateOtherFolder,
    BackupTargetState.accessDenied => locales.backupStateAccessDenied,
    BackupTargetState.diskFull => locales.backupStateDiskFull,
  };

  /// Kind of the message.
  InlineStatusKind get kind => switch (this) {
    BackupTargetState.connected => InlineStatusKind.success,
    BackupTargetState.notConfigured ||
    BackupTargetState.notConnected => InlineStatusKind.info,
    BackupTargetState.unreachable => InlineStatusKind.warning,
    _ => InlineStatusKind.error,
  };
}

import 'package:mml_admin/types/backup/backup_date_name.dart';
import 'package:mml_admin/types/backup/backup_letter_case.dart';
import 'package:mml_admin/types/backup/backup_part_type.dart';

/// Part of a folder or file name of the backup.
class BackupPart {
  /// The type.
  final BackupPartType type;

  /// The text of the type [BackupPartType.text].
  final String? text;

  /// Smallest number of digits of a number or null.
  final int? digits;

  /// Length of the name of the month or day of the week or null for a number.
  final BackupDateName? name;

  /// Letter case of the value.
  final BackupLetterCase letterCase;

  /// Text replacing the spaces of the value or null to keep them.
  final String? space;

  /// Text used for a missing value or null to leave the part out.
  final String? fallback;

  /// Initializes the part.
  const BackupPart(
    this.type, {
    this.text,
    this.digits,
    this.name,
    this.letterCase = BackupLetterCase.original,
    this.space,
    this.fallback,
  });

  /// Creates a fixed text.
  const BackupPart.text(String text) : this(BackupPartType.text, text: text);

  /// Reads the part of the server.
  factory BackupPart.fromJson(Map<String, dynamic> json) => BackupPart(
    BackupPartType.values.firstWhere((type) => type.key == json['type']),
    text: json['text'],
    digits: json['digits'],
    name: BackupDateName.values
        .where((name) => name.key == json['name'])
        .firstOrNull,
    letterCase: BackupLetterCase.values.firstWhere(
      (letterCase) => letterCase.key == json['case'],
      orElse: () => BackupLetterCase.original,
    ),
    space: json['space'],
    fallback: json['fallback'],
  );

  /// Returns the json for the server.
  Map<String, dynamic> toJson() => {
    'type': type.key,
    'text': text,
    'digits': digits,
    'name': name?.key,
    'case': letterCase.key,
    'space': space,
    'fallback': fallback,
  };
}

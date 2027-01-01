import 'package:mml_admin/models/backup/backup_rule.dart';

/// Settings of the backup.
class BackupSettings {
  /// Rule for the names of new files.
  final BackupRule rule;

  /// Initializes the settings.
  const BackupSettings({required this.rule});

  /// Reads the settings of the server.
  factory BackupSettings.fromJson(Map<String, dynamic> json) =>
      BackupSettings(rule: BackupRule.fromJson(json['rule']));

  /// Returns the json for the server.
  Map<String, dynamic> toJson() => {'rule': rule.toJson()};
}

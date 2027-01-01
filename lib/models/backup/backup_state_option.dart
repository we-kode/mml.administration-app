import 'package:mml_admin/extensions/backup/backup_display.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/types/backup/record_backup_state.dart';

/// A state of the backup, which can be selected in filters.
class BackupStateOption extends ModelBase {
  /// The state.
  final RecordBackupState state;

  /// Locales used for the name of the state.
  final AppLocalizations locales;

  /// Initializes the option.
  BackupStateOption(this.state, this.locales);

  @override
  String getDisplayDescription() => state.label(locales);

  @override
  dynamic getIdentifier() => state.index;
}

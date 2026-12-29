import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/warning_banner.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/backup.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/types/permissions.dart';

/// Banner for admins, who can solve problems of the backup. Shows nothing
/// while the backup works.
class BackupWarningBanner extends StatelessWidget {
  /// Initializes the banner.
  const BackupWarningBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: BackupService.getInstance().status,
      builder: (context, status, _) {
        var hasWarning =
            status != null && (status.isDelayed || status.problems > 0);
        if (!hasWarning ||
            !PermissionService.getInstance().can([
              Permissions.recordsBackup,
              Permissions.settingsBackup,
            ])) {
          return const SizedBox.shrink();
        }

        var locales = AppLocalizations.of(context)!;
        return WarningBanner(
          text: [
            if (status.isDelayed) locales.backupDelayed(status.waiting),
            if (status.problems > 0) locales.backupProblems(status.problems),
          ].join('\n'),
        );
      },
    );
  }
}

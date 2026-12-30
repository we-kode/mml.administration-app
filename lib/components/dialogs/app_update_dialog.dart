import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/settings/app_update_status.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';
import 'package:mml_admin/view_models/settings/app_update.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Dialog with the available update, its changes and the actions to install
/// it now or later.
class AppUpdateDialog extends StatelessWidget {
  /// Initializes the dialog.
  const AppUpdateDialog({super.key});

  /// Shows the update of the [vm].
  static Future<void> show(BuildContext context, AppUpdateViewModel vm) {
    return showDialog(
      context: context,
      builder: (context) => ChangeNotifierProvider.value(
        value: vm,
        child: const AppUpdateDialog(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final vm = context.watch<AppUpdateViewModel>();
    final downloading = vm.status == AppUpdateStatus.downloading;

    return AlertDialog(
      title: Text(locales.newUpdate),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: WkdSize.pane),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: WkdSpace.s2,
            children: [
              Text(locales.newVersion(vm.latestVersion ?? vm.currentVersion)),
              Text(locales.oldVersion(vm.currentVersion)),
              if (vm.changelog.isNotEmpty) ...[
                const SizedBox(height: WkdSpace.s2),
                SelectableText(
                  vm.changelog,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (vm.status == AppUpdateStatus.downloadFailed)
                InlineStatus(
                  text: locales.updateDownloadFailed,
                  kind: InlineStatusKind.error,
                ),
            ],
          ),
        ),
      ),
      actions: [
        if (!downloading)
          TextButton(
            onPressed: () {
              vm.dismiss();
              Navigator.pop(context);
            },
            child: Text(locales.later),
          ),
        DialogPrimaryButton(
          onPressed: downloading ? null : vm.startUpdate,
          label: downloading ? locales.downloading : locales.updateInstall,
        ),
      ],
    );
  }
}

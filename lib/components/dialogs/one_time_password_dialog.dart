import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';
import 'package:mml_admin/components/forms/copy_field.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Shows the one-time [password] of an admin to copy it. Only the close button
/// closes the dialog, as the password is not shown again.
Future<void> showOneTimePasswordDialog(BuildContext context, String password) {
  var locales = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(locales.oneTimePassword),
        content: SizedBox(
          width: WkdSize.dialog,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(locales.oneTimePasswordInfo),
              const SizedBox(height: WkdSpace.s4),
              CopyField(
                label: locales.oneTimePassword,
                value: password,
                monospace: true,
              ),
            ],
          ),
        ),
        actions: [
          DialogPrimaryButton(
            onPressed: () => Navigator.pop(context),
            label: locales.close,
          ),
        ],
      ),
    ),
  );
}

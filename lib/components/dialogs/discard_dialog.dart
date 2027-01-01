import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Asks whether the unsaved changes of a form are discarded. Returns true, if
/// they are.
Future<bool> showDiscardDialog(BuildContext context) {
  var locales = AppLocalizations.of(context)!;
  return showConfirmDialog(
    context,
    title: locales.discardChanges,
    message: locales.discardChangesInfo,
    action: locales.discard,
    destructive: true,
  );
}

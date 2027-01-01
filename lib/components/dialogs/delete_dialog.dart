import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Asks to confirm an action with the [title] and the [message]. The
/// confirming button is named with the [action] and colored as error, if the
/// action is [destructive]. Returns true, if the action is confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool destructive = false,
}) async {
  var locales = AppLocalizations.of(context)!;
  var confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    // a tap outside keeps the dialog open, escape still cancels it
    builder: (context) => CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.pop(context, false),
      },
      child: AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(locales.cancel),
          ),
          DialogPrimaryButton(
            onPressed: () => Navigator.pop(context, true),
            destructive: destructive,
            label: action,
          ),
        ],
      ),
    ),
  );
  return confirmed ?? false;
}

/// Shows a confirmation dialog for deletion. A custom [message] replaces the
/// default confirmation text.
Future<bool> showDeleteDialog(BuildContext context, {String? message}) {
  var locales = AppLocalizations.of(context)!;
  return showConfirmDialog(
    context,
    title: locales.deleteQuestion,
    message: message ?? locales.deleteConfirmation,
    action: locales.remove,
    destructive: true,
  );
}

/// Runs [delete] behind the progress indicator after the user confirmed it,
/// see [showDeleteDialog]. Returns whether it succeeded, so lists are only
/// loaded again after a deletion. Errors are shown by the api service, others
/// are passed to [onError].
Future<bool> deleteConfirmed(
  BuildContext context,
  Future<void> Function() delete, {
  String? message,
  void Function(Object error)? onError,
}) async {
  if (!await showDeleteDialog(context, message: message)) {
    return false;
  }

  try {
    await withProgress(delete);
    return true;
  } catch (e) {
    onError?.call(e);
    return false;
  }
}

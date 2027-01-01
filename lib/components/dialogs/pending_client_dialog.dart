import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/types/clients/pending_decision.dart';

/// Asks what happens to a registered device, which is not approved yet.
/// Returns null, if the admin goes on with the approval.
Future<PendingDecision?> showPendingClientDialog(BuildContext context) {
  final locales = AppLocalizations.of(context)!;
  return showDialog<PendingDecision>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(locales.pendingClientQuestion),
      content: Text(locales.pendingClientInfo),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(locales.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, PendingDecision.reject),
          child: Text(locales.rejectClient),
        ),
        DialogPrimaryButton(
          onPressed: () => Navigator.pop(context, PendingDecision.later),
          label: locales.decideLater,
        ),
      ],
    ),
  );
}

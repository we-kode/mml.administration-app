import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/account/session.dart';
import 'package:mml_admin/services/account/auth.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model for the dialog, that manages the login sessions of the admin.
class SessionsViewModel extends ChangeNotifier with DisposableNotifier {
  /// [AuthService] used to load and end the sessions.
  final AuthService _service;

  /// Active sessions of the admin.
  List<Session> sessions = [];

  /// Initializes the view model with the [service] or the default one.
  SessionsViewModel({AuthService? service})
    : _service = service ?? AuthService.getInstance();

  /// Loads the active sessions.
  Future<bool> init() async {
    try {
      sessions = await _service.getSessions();
    } catch (_) {
      // Errors are shown by the api service.
    }

    return true;
  }

  /// Ends the [session] after the admin confirmed it. Ending the session of
  /// this app instance logs the admin out.
  Future<void> end(BuildContext context, Session session) async {
    var message = AppLocalizations.of(context)!.sessionEndInfo;
    if (!await showDeleteDialog(context, message: message)) {
      return;
    }

    if (session.isCurrent) {
      if (context.mounted) {
        await _logout(context);
      }
      return;
    }

    try {
      await _service.endSession(session.id);
      sessions.remove(session);
      notifyListeners();
    } catch (_) {
      // Errors are shown by the api service.
    }
  }

  /// Ends all sessions of the admin after the admin confirmed it and logs out.
  Future<void> logoutAllDevices(BuildContext context) async {
    var message = AppLocalizations.of(context)!.logoutAllDevicesInfo;
    if (!await showDeleteDialog(context, message: message)) {
      return;
    }

    try {
      await _service.endAllSessions();
    } catch (_) {
      // Errors are shown by the api service.
      return;
    }

    if (context.mounted) {
      await _logout(context);
    }
  }

  Future<void> _logout(BuildContext context) async {
    Navigator.pop(context);
    await _service.logout();
  }
}

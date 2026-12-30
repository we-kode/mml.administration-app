import 'package:mml_admin/extensions/federation/federation_error.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/federation/federation.dart';

/// Returns the result of the [action] or null, if it failed. The reason, why
/// the server rejected it, is shown, other errors are shown by the api service.
Future<T?> runFederationAction<T>(
  AppLocalizations locales,
  Future<T> Function() action,
) async {
  try {
    return await action();
  } on FederationException catch (e) {
    MessengerService.getInstance().showMessage(e.message(locales));
  } catch (_) {
    // Errors are shown by the api service.
  }
  return null;
}

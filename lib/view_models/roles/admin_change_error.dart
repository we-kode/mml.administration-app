import 'package:dio/dio.dart';
import 'package:mml_admin/extensions/roles/permission_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/common/messenger.dart';

/// Shows, why the server rejected a change of admins or roles, if the [error]
/// tells it. Other errors are shown by the api service.
void showAdminChangeError(AppLocalizations locales, Object error) {
  var message = error is DioException
      ? locales.adminChangeError(error.response?.data)
      : null;
  if (message != null) {
    MessengerService.getInstance().showMessage(message);
  }
}

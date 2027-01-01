import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Service that shows messages in the snackbar of the app.
class MessengerService {
  /// Instance of the messenger service.
  static final MessengerService _instance = MessengerService._();

  /// Global key to access the state of the snackbar.
  final GlobalKey<ScaffoldMessengerState> snackbarKey = GlobalKey();

  /// Private constructor of the service.
  MessengerService._();

  /// Returns the singleton instance of the [MessengerService].
  static MessengerService getInstance() {
    return _instance;
  }

  AppLocalizations get _locales =>
      AppLocalizations.of(snackbarKey.currentContext!)!;

  /// Translated string for a message if a record is not found.
  String get notFound => _locales.notFound;

  /// Shows the given [text] in the app snackbar.
  void showMessage(String text) {
    final SnackBar snackBar = SnackBar(content: Text(text));
    snackbarKey.currentState?.showSnackBar(snackBar);
  }

  /// Translated string for bad certificate errors.
  String get badCertificate => _locales.badCertificate;

  /// Returns the translated string for unexpected errors with the passed
  /// [message].
  String unexpectedError(String message) => _locales.unexpectedError(message);

  /// Translated string for forbidden errors.
  String get forbidden => _locales.forbidden;

  /// Translated string for incorrect credentials errors.
  String get incorrectCredentials => _locales.incorrectCredentials;

  /// Message, when a device was deleted instead of approved.
  String get clientRejected => _locales.clientRejected;

  /// Message, when the login failed too often.
  String get tooManyLogins => _locales.tooManyLogins;

  /// Translated string for a message if the user gets automatically logged out.
  String get relogin => _locales.relogin;

  /// Translated string for to large file errors for [fileName].
  String fileToLarge(String fileName) => _locales.toLargeFile(fileName);

  /// Translated string for [error] accured on [fileName].
  String uploadingFileFailed(String fileName, String error) =>
      _locales.uploadingFileFailed(fileName, error);

  /// Translated confirmation of a saved form.
  String get saved => _locales.saved;

  /// Translated string for a message if the cache is cleared successfully.
  String get cacheCleared => _locales.cacheCleared;

  /// Translated string for a message if the cache could not be cleared.
  String get cacheClearedFailed => _locales.cacheClearedFailed;
}

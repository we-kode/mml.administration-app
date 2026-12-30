import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/route_arguments/change_password.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/users/user.dart';
import 'package:mml_admin/view_models/common/backend_errors.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// View model of the change password screen.
class ChangePasswordViewModel extends ChangeNotifier with BackendErrors {
  /// Route of the change password screen.
  static String route = '/change_password';

  final RouterService _routerService = RouterService.getInstance();

  /// [UserService] used to load data of the current user.
  final UserService _userService;

  /// Creates the view model. The [service] is only passed in tests.
  ChangePasswordViewModel({UserService? service})
    : _userService = service ?? UserService.getInstance();

  /// Instance of the messenger service, to show messages with.
  final MessengerService _messenger = MessengerService.getInstance();

  /// Current user passed to this route after successfull login.
  late User user;

  /// Indicates, taht the change password screen can be closed, as it has been
  /// manually triggered.
  late bool isCloseable;

  /// Locales of the application.
  late AppLocalizations locales;

  /// Global key of the change password form.
  ///
  /// Is used to call validate and save on the form.
  final formKey = GlobalKey<FormState>();

  /// Name of the old password field in the errors response.
  final String actualPasswordField = 'OldPassword';

  /// Name of the new password field in the errors response.
  final String newPasswordField = 'NewPassword';

  /// The old password set in the form.
  String? actualPassword;

  /// The new entered password.
  String? newPassword;

  /// The validation of right entered new password.
  String? newConfirmPassword;

  /// Initialize the change password view model.
  Future<bool> init(BuildContext context) async {
    return Future<bool>.microtask(() async {
      if (!context.mounted) {
        return false;
      }

      var args =
          ModalRoute.of(context)!.settings.arguments as ChangePasswordArguments;
      user = args.user;
      isCloseable = args.isManualTriggered;
      locales = AppLocalizations.of(context)!;

      return true;
    });
  }

  /// Validates the given [password] and returns an error message or null if
  /// the password is valid.
  String? validateActualPassword(String? password) {
    if ((actualPassword ?? '').isEmpty) {
      return locales.invalidPassword;
    }

    return withBackendErrors(actualPasswordField, null);
  }

  /// Validates the given [password] and returns an error message or null if
  /// the password is valid. An initial or one-time password must not be kept.
  String? validateNewPassword(String? password) {
    if (!isCloseable &&
        (password ?? '').isNotEmpty &&
        password == actualPassword) {
      return locales.passwordNotChanged;
    }

    return _validatePassword(password);
  }

  /// Validates the given [password] and returns an error message or null if
  /// the password is valid.
  String? validateConfirmPassword(String? password) {
    return _validatePassword(password);
  }

  String? _validatePassword(String? password) {
    if ((password ?? '').isEmpty) {
      return locales.invalidPassword;
    }

    if (newPassword != newConfirmPassword) {
      return locales.invalidConfirmPasswords;
    }

    return withBackendErrors(newPasswordField, null);
  }

  /// Tries to confirm new password.
  ///
  /// On success the user will be transfered to the main view.
  Future<void> confirmPassword() async {
    errors.clear();
    await saveForm(
      formKey,
      () async {
        await withProgress(
          () => _userService.updateUser(
            User(
              name: user.name,
              oldPassword: actualPassword,
              newPassword: newPassword,
            ),
          ),
        );
        await afterConfirmation();
      },
      onError: (e) {
        if (e.response?.data == 'USER_UPDATE_FAILED') {
          _messenger.showMessage(locales.updatePasswordFailed);
        }
      },
    );
  }

  /// Redirects to the [MainScreen].
  Future afterConfirmation() async {
    await _routerService.navigatorKey.currentState!.pushReplacementNamed(
      MainViewModel.route,
    );
  }

  /// Returns to calling screen.
  void cancel() {
    _routerService.navigatorKey.currentState!.pop();
  }
}

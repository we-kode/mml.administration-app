import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/dialogs/one_time_password_dialog.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/roles/role.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/roles/role.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/users/user.dart';
import 'package:mml_admin/view_models/common/backend_errors.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';
import 'package:mml_admin/view_models/roles/admin_change_error.dart';

/// ViewModel of the create/edit dialog for users.
class UsersEditDialogViewModel extends ChangeNotifier
    with DisposableNotifier, BackendErrors {
  final PermissionService _permissions = PermissionService.getInstance();

  /// [UserService] that handles the requests to the server.
  final UserService _userService;

  /// Key of the user edit form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Name of name field in the errors response.
  final String nameField = 'Name';

  /// Name of password field in the errors response.
  final String passwordField = 'Password';

  /// User model for creationd or modification.
  late User user;

  /// Locales of the application.
  late AppLocalizations locales;

  /// Flag that indicates whether the user is successful loaded.
  bool userLoadedSuccessfully = false;

  /// Initializes the view model.
  UsersEditDialogViewModel({@visibleForTesting UserService? service})
    : _userService = service ?? UserService.getInstance();

  /// Whether the password is entered: for new admins and on servers, which
  /// cannot reset it.
  bool get entersPassword => user.id == null || user.canResetPassword == null;

  /// Whether the password can be reset.
  bool get canResetPassword => user.canResetPassword ?? false;

  /// Whether name and password may be changed.
  bool get canEditUser => _permissions.can([
    user.id == null ? Permissions.adminsCreate : Permissions.adminsEdit,
  ]);

  /// Whether the roles of the admin may be changed.
  bool get canAssignRoles => _permissions.can([Permissions.adminsAssignRoles]);

  /// Whether the server supports roles.
  bool get rolesSupported => _permissions.rolesSupported;

  /// Whether the admin may save changes in the dialog.
  bool get canSave => canEditUser || canAssignRoles;

  /// Loads the roles that can be assigned.
  Future<ModelList> getRoles() {
    return RoleService.getInstance().getRoles(null, 0, -1);
  }

  /// Sets the selected [roles] of the admin.
  void setRoles(List<Role> roles) {
    user.roles = roles;
  }

  /// Initializes the ViewModel and loads the user with the given [userId] or
  /// creates an new user model if the id is not passed.
  Future<bool> init(BuildContext context, int? userId) async {
    locales = AppLocalizations.of(context)!;
    return loadForm(context, () async {
      user = userId == null ? User() : await _userService.getUser(userId);
      userLoadedSuccessfully = true;
      notifyListeners();
    });
  }

  /// Whether an existing user keeps the password, as no new one is entered.
  bool get keepsPassword => user.id != null && (user.password ?? '').isEmpty;

  /// Label for the password field.
  String get passwordLabel {
    if (user.id == null) {
      return locales.password.required;
    }

    return keepsPassword ? locales.passwordUnchanged : locales.password;
  }

  /// Validates the given [username] and returns an error message or null if
  /// the name is valid.
  String? validateUsername(String? username) {
    var error = (username ?? '').isNotEmpty ? null : locales.invalidUsername;

    return withBackendErrors(nameField, error);
  }

  /// Validates the given [password] and returns an error message or null if
  /// the password is valid.
  String? validatePassword(String? password) {
    var error = (password ?? '').isNotEmpty || user.id != null
        ? null
        : locales.invalidPassword;

    return withBackendErrors(passwordField, error);
  }

  /// Sets the passed [password] to the user.
  set password(String? password) {
    user.password = password;
    notifyListeners();
  }

  /// Resets the password after the admin confirmed it and shows the one-time
  /// password.
  Future<void> resetPassword(BuildContext context) async {
    if (!await showConfirmDialog(
      context,
      title: locales.resetPasswordQuestion,
      message: locales.resetPasswordInfo,
      action: locales.resetPasswordAction,
      destructive: true,
    )) {
      return;
    }

    try {
      var password = await withProgress(
        () => _userService.resetPassword(user.id!),
      );
      if (context.mounted) {
        await showOneTimePasswordDialog(context, password);
      }
    } catch (e) {
      showAdminChangeError(locales, e);
    }
  }

  /// Saves (creates or updates) the user and returns whether the form is done.
  Future<bool> saveUser() async =>
      userLoadedSuccessfully &&
      await saveForm(
        formKey,
        () => user.id != null
            ? _userService.updateUser(user)
            : _userService.createUser(user),
        onError: (e) => showAdminChangeError(locales, e),
      );
}

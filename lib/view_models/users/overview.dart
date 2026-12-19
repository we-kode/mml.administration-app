import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/permission_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/models/role.dart';
import 'package:mml_admin/models/user.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/services/role.dart';
import 'package:mml_admin/services/user.dart';
import 'package:mml_admin/components/delete_dialog.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/types/permissions.dart';

/// View model for the users overview screen.
class UsersOverviewViewModel extends ChangeNotifier {
  /// Route for the users overview screen.
  static String route = '/users';

  final MessengerService _messengerService = MessengerService.getInstance();
  final RouterService _routerService = RouterService.getInstance();

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether admins can be created.
  bool get canCreate => _permissions.can([Permissions.adminsCreate]);

  /// Whether roles can be assigned, which needs a server with roles.
  bool get canAssignRoles =>
      _permissions.rolesSupported &&
      _permissions.can([Permissions.adminsAssignRoles]);

  /// Whether admins can be deleted.
  bool get canDelete => _permissions.can([Permissions.adminsDelete]);

  /// [UserService] that handles the requests to the server.
  final UserService _userService = UserService.getInstance();

  /// Roles that can be assigned.
  ModelList roles = ModelList([], 0, 0);

  /// Id of the signed in admin.
  int? ownId;

  /// Initializes the view model.
  Future<bool> init() async {
    try {
      ownId = (await _userService.getUserInfo())?.id;
      if (_permissions.rolesSupported) {
        roles = await RoleService.getInstance().getRoles(null, 0, -1);
      }
    } catch (e) {
      // Catch all errors and do nothing, since handled by api service!
    }
    return true;
  }

  /// Whether the signed in admin may change the roles of the [user]. Nobody
  /// changes the own roles and only superadmins those of admins with full
  /// access.
  bool canEditRoles(User user) {
    var assigned = user.roles ?? [];
    return user.id != ownId &&
        (_permissions.isSuperadmin ||
            !roles.whereType<Role>().any(
              (role) => role.isFullAccess && assigned.contains(role),
            ));
  }

  /// Assigns the [changedRoles] to the [user]. The roles of the server are
  /// shown again, if it rejects the change.
  Future<void> rolesChanged(
    User user,
    List<ModelBase> changedRoles,
    AppLocalizations locales,
  ) async {
    var previous = user.roles;
    user.roles = changedRoles.cast<Role>().toList();
    try {
      await _userService.updateUser(user);
    } catch (e) {
      var message = e is DioException
          ? locales.adminChangeError(e.response?.data)
          : null;
      if (message != null) {
        _messengerService.showMessage(message);
      }
      try {
        user.roles = (await _userService.getUser(user.id!)).roles;
      } catch (e) {
        user.roles = previous;
      }
      notifyListeners();
    }
  }

  /// Loads the user with the passing [filter] starting at [offset] and loading
  /// [take] data.
  Future<ModelList> loadUsers({
    String? filter,
    int? offset,
    int? take,
    dynamic subfilter,
  }) async {
    return await _userService.getUsers(filter, offset, take);
  }

  /// Deletes the users with the passed [users] or or aborts, if the user
  /// cancels the operation.
  Future<bool> deleteUsers<T>(BuildContext context, List<T> users) async {
    var locales = AppLocalizations.of(context)!;
    var shouldDelete = await showDeleteDialog(context);

    if (shouldDelete) {
      try {
        showProgressIndicator();
        await _userService.deleteUsers(
          users.map<int>((T e) => (e as User).getIdentifier()).toList(),
        );
        _routerService.navigatorKey.currentState!.pop();
      } catch (e) {
        _routerService.navigatorKey.currentState!.pop();
        var message = e is DioException
            ? locales.adminChangeError(e.response?.data)
            : null;
        if (message != null) {
          _messengerService.showMessage(message);
        }
        // Do not reload list on error!
        return false;
      }
    }

    return shouldDelete;
  }
}

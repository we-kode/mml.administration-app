import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/roles/role.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/roles/role.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/roles/admin_change_error.dart';

/// View model for the admin roles overview screen.
class RolesOverviewViewModel extends ChangeNotifier {
  /// Route for the roles overview screen.
  static String route = '/roles';

  final RoleService _roleService = RoleService.getInstance();

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether the admin may create roles.
  bool get canCreate => _permissions.can([Permissions.rolesCreate]);

  /// Whether the admin may delete roles.
  bool get canDelete => _permissions.can([Permissions.rolesDelete]);

  /// Loads the roles with the passed [filter] starting at [offset] and loading
  /// [take] data.
  Future<ModelList> loadRoles({
    String? filter,
    int? offset,
    int? take,
    dynamic subfilter,
  }) async {
    return await _roleService.getRoles(filter, offset, take);
  }

  /// Deletes the passed [roles] or aborts, if the admin cancels the operation.
  Future<bool> deleteRoles<ModelBase>(
    BuildContext context,
    List<ModelBase> roles,
  ) {
    var locales = AppLocalizations.of(context)!;
    return deleteConfirmed(
      context,
      () => _roleService.deleteRoles(
        roles.map<int>((ModelBase e) => (e as Role).getIdentifier()).toList(),
      ),
      onError: (e) => showAdminChangeError(locales, e),
    );
  }
}

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/delete_dialog.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/extensions/permission_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/models/role.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/services/role.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/types/permissions.dart';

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
  ) async {
    var locales = AppLocalizations.of(context)!;
    var shouldDelete = await showDeleteDialog(context);
    if (!shouldDelete) {
      return false;
    }

    try {
      showProgressIndicator();
      await _roleService.deleteRoles(
        roles.map<int>((ModelBase e) => (e as Role).getIdentifier()).toList(),
      );
      return true;
    } on DioException catch (e) {
      var message = locales.adminChangeError(e.response?.data);
      if (message != null) {
        MessengerService.getInstance().showMessage(message);
      }

      return false;
    } finally {
      RouterService.getInstance().navigatorKey.currentState!.pop();
    }
  }
}

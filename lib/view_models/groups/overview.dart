import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/groups/group.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';

/// View model for the client groups overview screen.
class GroupsOverviewViewModel extends ChangeNotifier {
  /// Route for the client groups overview screen.
  static String route = '/groups';

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether groups can be created.
  bool get canCreate => _permissions.can([Permissions.groupsCreate]);

  /// Whether groups can be changed.
  bool get canEdit => _permissions.can([Permissions.groupsEdit]);

  /// Whether groups can be deleted.
  bool get canDelete => _permissions.can([Permissions.groupsDelete]);

  /// [GroupService] used to load data for the groups overview screen.
  final GroupService _groupService = GroupService.getInstance();

  /// Loads the groups with the passed [filter] starting at [offset] and
  /// loading [take] data.
  Future<ModelList> loadGroups({
    String? filter,
    int? offset,
    int? take,
    dynamic subfilter,
  }) async {
    return await _groupService.getGroups(filter, offset, take);
  }

  /// Deletes the groups with the passed [groups] or or aborts, if the user
  /// cancels the operation.
  Future<bool> deleteGroups<ModelBase>(
    BuildContext context,
    List<ModelBase> groups,
  ) async {
    var shouldDelete = await showDeleteDialog(context);

    if (shouldDelete) {
      try {
        await withProgress(
          () => _groupService.deleteGroups(
            groups
                .map<String>((ModelBase e) => (e as Group).getIdentifier())
                .toList(),
          ),
        );
      } catch (e) {
        // Do not reload list on error!
        return false;
      }
    }

    return shouldDelete;
  }
}

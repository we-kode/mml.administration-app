import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/models/roles/role.dart';
import 'package:mml_admin/view_models/roles/overview.dart';
import 'package:mml_admin/views/roles/edit.dart';
import 'package:provider/provider.dart';

/// Overview screen of the admin roles.
class RolesOverviewScreen extends StatelessWidget {
  /// Initializes the instance.
  const RolesOverviewScreen({super.key});

  /// Builds the overview screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RolesOverviewViewModel>(
      create: (context) => RolesOverviewViewModel(),
      builder: (context, _) {
        var vm = Provider.of<RolesOverviewViewModel>(context, listen: false);

        return AsyncListView(
          deleteItems: vm.canDelete
              ? <T>(List<T> items) => vm.deleteRoles(context, items)
              : null,
          showAddButton: vm.canCreate,
          addItem: () async {
            return await showSideSheet(
              context: context,
              builder: (BuildContext context) {
                return const RoleEditDialog(roleId: null);
              },
            );
          },
          editItem: (ModelBase role, Subfilter? subfilter) async {
            return await showSideSheet(
              context: context,
              reopen: true,
              builder: (BuildContext context) {
                return RoleEditDialog(roleId: (role as Role).id);
              },
            );
          },
          loadData: vm.loadRoles,
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/view_models/groups/overview.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/views/groups/edit.dart';
import 'package:provider/provider.dart';

/// Overview screen of the client groups.
class GroupsOverviewScreen extends StatelessWidget {
  /// Initializes the instance.
  const GroupsOverviewScreen({super.key});

  /// Builds the overview screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GroupsOverviewViewModel>(
      create: (context) => GroupsOverviewViewModel(),
      builder: (context, _) {
        var vm = Provider.of<GroupsOverviewViewModel>(context, listen: false);

        return AsyncListView(
          deleteItems: vm.canDelete
              ? <T>(List<T> items) => vm.deleteGroups(context, items)
              : null,
          showAddButton: vm.canCreate,
          addItem: () async {
            return await showSideSheet(
              context: context,
              builder: (BuildContext context) {
                return const GroupEditDialog(groupId: null);
              },
            );
          },
          editItem: !vm.canEdit
              ? null
              : (ModelBase group, Subfilter? subfilter) async {
                  return await showSideSheet(
                    context: context,
                    reopen: true,
                    builder: (BuildContext context) {
                      return GroupEditDialog(groupId: (group as Group).id);
                    },
                  );
                },
          loadData: vm.loadGroups,
        );
      },
    );
  }
}

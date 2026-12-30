import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/components/lists/item_action.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/view_models/livestreams/overview.dart';
import 'package:mml_admin/views/livestreams/edit.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Overview of the livestreams with their live state.
class LiveStreamsScreen extends StatelessWidget {
  /// Initializes the instance.
  const LiveStreamsScreen({super.key});

  /// Builds the live stream overview screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LiveStreamsViewModel>(
      create: (context) => LiveStreamsViewModel(),
      builder: (context, _) {
        var vm = Provider.of<LiveStreamsViewModel>(context, listen: false);

        return AsyncContent<bool>(
          load: () => vm.init(context),
          builder: (context, result) {
            if (!vm.supported) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(WkdSpace.s6),
                  child: Text(
                    AppLocalizations.of(context)!.livestreamServerTooOld,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              );
            }
            return AsyncListView(
              showAddButton: vm.canCreate,
              deleteItems: vm.canDelete
                  ? <T>(List<T> items) => vm.delete(context, items)
                  : null,
              addItem: () async {
                return await showSideSheet(
                  context: context,
                  builder: (BuildContext context) {
                    return const LivestreamEditDialog(id: null);
                  },
                );
              },
              editItem: !vm.canEdit
                  ? null
                  : (ModelBase stream, Subfilter? subfilter) async {
                      return await showSideSheet(
                        context: context,
                        reopen: true,
                        builder: (BuildContext context) {
                          return LivestreamEditDialog(
                            id: (stream as Livestream).recordId,
                          );
                        },
                      );
                    },
              loadData: vm.load,
              availableTags: vm.groups,
              onChangedAvailableTags: (item, changedTags) =>
                  vm.groupsChanged(item, changedTags),
              itemActions: [
                if (vm.canAssignGroups)
                  ItemAction(
                    icon: Symbols.assignment_add,
                    label: AppLocalizations.of(context)!.assignTo,
                    run: <T>(List<T> items) async {
                      var selectedGroups = await AsyncSelectListDialog.assign(
                        context,
                        title: AppLocalizations.of(
                          context,
                        )!.permissionAssignGroups,
                        loadData: ({filter, offset, take}) => vm.loadGroups(),
                        loadInitial: () => vm.loadAssignedGroups(
                          items
                              .map((e) => (e as Livestream).recordId!)
                              .toList(),
                        ),
                      );
                      if (selectedGroups == null) {
                        return false;
                      }

                      await withProgress(
                        () => vm.assignGroups(
                          items,
                          selectedGroups.$1,
                          selectedGroups.$2,
                        ),
                      );
                      return true;
                    },
                  ),
              ],
              enableFastActionSwitch: vm.canAssignGroups,
            );
          },
        );
      },
    );
  }
}

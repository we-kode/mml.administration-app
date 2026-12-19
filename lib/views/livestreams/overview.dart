import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/async_list_view.dart';
import 'package:mml_admin/components/async_select_list_dialog.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/models/subfilter.dart';
import 'package:mml_admin/view_models/livestreams/overview.dart';
import 'package:mml_admin/views/livestreams/edit.dart';
import 'package:provider/provider.dart';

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

        return FutureBuilder(
          future: vm.init(context),
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!vm.supported) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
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
                return await showDialog(
                  barrierDismissible: false,
                  context: context,
                  builder: (BuildContext context) {
                    return const LivestreamEditDialog(id: null);
                  },
                );
              },
              editItem: !vm.canEdit
                  ? null
                  : (ModelBase stream, Subfilter? subfilter) async {
                      return await showDialog(
                        barrierDismissible: false,
                        context: context,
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
              assignItems: !vm.canAssignGroups
                  ? null
                  : <T>(List<T> items) async {
                      var selectedGroups = await showDialog(
                        barrierDismissible: false,
                        context: context,
                        builder: (BuildContext context) {
                          return AsyncSelectListDialog(
                            loadData: ({filter, offset, take}) =>
                                vm.loadGroups(),
                            initialSelected: const [],
                            threeState: true,
                            loadInitial: () => vm.loadAssignedGroups(
                              items
                                  .map((e) => (e as Livestream).recordId!)
                                  .toList(),
                            ),
                          );
                        },
                      );
                      if (selectedGroups == null) {
                        return false;
                      }

                      await vm.assignGroups(
                        items,
                        List<String>.from(selectedGroups[0]),
                        List<String>.from(selectedGroups[1]),
                      );
                      return true;
                    },
              enableFastActionSwitch: vm.canAssignGroups,
            );
          },
        );
      },
    );
  }
}

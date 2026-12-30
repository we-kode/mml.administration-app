import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/components/lists/item_action.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/view_models/clients/overview.dart';
import 'package:mml_admin/views/clients/client_tag_filter.dart';
import 'package:mml_admin/views/clients/edit.dart';
import 'package:mml_admin/views/clients/register.dart';
import 'package:provider/provider.dart';

/// Overview screen of the app clients of the music lib.
class ClientsScreen extends StatelessWidget {
  /// Initializes the instance.
  const ClientsScreen({super.key});

  /// Builds the clients overview screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ClientsViewModel>(
      create: (context) => ClientsViewModel(),
      builder: (context, _) {
        var vm = Provider.of<ClientsViewModel>(context, listen: false);

        return AsyncContent<bool>(
          load: () => vm.init(context),
          builder: (context, _) {
            return Consumer<ClientsViewModel>(
              builder: (context, vm, child) {
                return AsyncListView(
                  showAddButton: vm.canRegister,
                  addRequested: ClientsViewModel.registerRequested,
                  subfilter: ClientTagFilterView(
                    tagFilter: vm.tagFilter,
                    clients: vm.clientCount,
                    onlineSupported: vm.onlineSupported,
                  ),
                  deleteItems: vm.canDelete
                      ? <T>(List<T> items) => vm.deleteClients(items, context)
                      : null,
                  addItem: () async {
                    return await showSideSheet(
                      context: context,
                      builder: (BuildContext context) {
                        return const ClientRegisterDialog();
                      },
                    );
                  },
                  editItem: !vm.canEdit
                      ? null
                      : (ModelBase client, Subfilter? subfilter) async {
                          return await showSideSheet(
                            context: context,
                            reopen: true,
                            builder: (BuildContext context) {
                              return ClientEditDialog(
                                clientId: (client as Client).clientId,
                              );
                            },
                          );
                        },
                  loadData: vm.loadClients,
                  availableTags: vm.groups,
                  onChangedAvailableTags: (item, changedTags) =>
                      vm.groupsChanged(item, changedTags),
                  itemActions: [
                    if (vm.canAssignGroups)
                      ItemAction(
                        icon: Symbols.assignment_add,
                        label: AppLocalizations.of(context)!.assignTo,
                        run: <T>(List<T> clients) async {
                          var result = await AsyncSelectListDialog.assign(
                            context,
                            title: AppLocalizations.of(
                              context,
                            )!.permissionAssignGroups,
                            loadData: ({filter, offset, take}) =>
                                vm.loadGroups(),
                            loadInitial: () => vm.loadAssignedGroups(
                              clients
                                  .map((e) => (e as Client).clientId!)
                                  .toList(),
                            ),
                          );

                          if (result == null) {
                            return false;
                          }

                          await withProgress(
                            () =>
                                vm.assignGroups(clients, result.$1, result.$2),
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
      },
    );
  }
}

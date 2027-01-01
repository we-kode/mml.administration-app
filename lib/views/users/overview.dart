import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/components/lists/item_action.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/view_models/users/overview.dart';
import 'package:mml_admin/views/users/edit.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:provider/provider.dart';

/// Overview screen of the administration users of the music lib.
class UsersOverviewScreen extends StatelessWidget {
  /// Initializes the instance.
  const UsersOverviewScreen({super.key});

  /// Builds the overview screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<UsersOverviewViewModel>(
      create: (context) => UsersOverviewViewModel(),
      builder: (context, _) {
        var vm = Provider.of<UsersOverviewViewModel>(context, listen: false);

        return AsyncContent(
          load: () => vm.init(),
          builder: (context, result) {
            return Consumer<UsersOverviewViewModel>(
              builder: (context, vm, child) {
                return AsyncListView(
                  deleteItems: vm.canDelete
                      ? <T>(List<T> items) => vm.deleteUsers(context, items)
                      : null,
                  showAddButton: vm.canCreate,
                  addItem: () async {
                    return await showSideSheet(
                      context: context,
                      builder: (BuildContext context) {
                        return const UsersEditDialog(userId: null);
                      },
                    );
                  },
                  editItem: (ModelBase user, Subfilter? subfilter) async {
                    return await showSideSheet(
                      context: context,
                      reopen: true,
                      builder: (BuildContext context) {
                        return UsersEditDialog(userId: (user as User).id);
                      },
                    );
                  },
                  loadData: vm.loadUsers,
                  availableTags: vm.roles,
                  onChangedAvailableTags: (user, roles) => vm.rolesChanged(
                    user as User,
                    roles,
                    AppLocalizations.of(context)!,
                  ),
                  canEditTags: (user) => vm.canEditRoles(user as User),
                  itemActions: [
                    if (vm.canAssignRoles)
                      ItemAction(
                        icon: Symbols.assignment_add,
                        label: AppLocalizations.of(context)!.assignTo,
                        run: <T>(List<T> users) async {
                          var locales = AppLocalizations.of(context)!;
                          var result = await AsyncSelectListDialog.assign(
                            context,
                            title: locales.permissionAssignRoles,
                            loadData: ({filter, offset, take}) async =>
                                vm.roles,
                            loadInitial: () => vm.loadAssignedRoles(users),
                          );
                          if (result == null || !context.mounted) {
                            return false;
                          }

                          await vm.assignRoles(
                            users,
                            result.$1,
                            result.$2,
                            locales,
                          );
                          return true;
                        },
                      ),
                  ],
                  enableFastActionSwitch: vm.canAssignRoles,
                );
              },
            );
          },
        );
      },
    );
  }
}

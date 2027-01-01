import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/components/lists/item_action.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/common/group_assignment.dart';

/// Returns the action of a list, in which the admin chooses the groups of the
/// selected items.
ItemAction assignGroupsAction(BuildContext context, GroupAssignment vm) {
  var locales = AppLocalizations.of(context)!;
  return ItemAction(
    icon: Symbols.assignment_add,
    label: locales.assignTo,
    run: <T>(List<T> items) async {
      var chosen = await AsyncSelectListDialog.assign(
        context,
        title: locales.permissionAssignGroups,
        loadData: ({filter, offset, take}) async => vm.groups,
        loadInitial: () => vm.loadAssignedGroups(items),
      );
      if (chosen == null) {
        return false;
      }

      await withProgress(() => vm.assignGroups(items, chosen.$1, chosen.$2));
      return true;
    },
  );
}

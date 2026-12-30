import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/share/share_rule.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/view_models/share/overview.dart';
import 'package:mml_admin/views/share/edit.dart';
import 'package:provider/provider.dart';

/// Overview screen of the rules, which allow the clients of groups to share
/// records.
class ShareRulesScreen extends StatelessWidget {
  /// Initializes the instance.
  const ShareRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ShareRulesViewModel>(
      create: (context) => ShareRulesViewModel(),
      builder: (context, _) {
        var vm = Provider.of<ShareRulesViewModel>(context, listen: false);

        return AsyncContent<bool>(
          load: () => vm.loaded,
          builder: (context, result) {
            if (!vm.isSupported) {
              return Center(
                child: Text(AppLocalizations.of(context)!.shareNotSupported),
              );
            }

            return AsyncListView(
              deleteItems: vm.canDelete
                  ? <T>(List<T> items) => vm.delete(context, items)
                  : null,
              showAddButton: vm.canCreate,
              addItem: () async =>
                  await showSideSheet<bool>(
                    context: context,
                    builder: (context) => const ShareRuleEditDialog(id: null),
                  ) ??
                  false,
              editItem: !vm.canEdit
                  ? null
                  : (ModelBase item, Subfilter? subfilter) async =>
                        await showSideSheet<bool>(
                          context: context,
                          reopen: true,
                          builder: (context) =>
                              ShareRuleEditDialog(id: (item as ShareRule).id),
                        ) ??
                        false,
              loadData: vm.load,
              availableTags: vm.groups,
              onChangedAvailableTags: vm.groupsChanged,
              enableFastActionSwitch: vm.canEdit,
            );
          },
        );
      },
    );
  }
}

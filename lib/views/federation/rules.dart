import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/federation/rule_list_item.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/async_list_view.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/models/federation/rule.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/view_models/federation/rules.dart';
import 'package:mml_admin/views/federation/rule.dart';
import 'package:provider/provider.dart';

/// List of the synchronization rules for all partners.
class RulesView extends StatelessWidget {
  /// Initializes the view.
  const RulesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RulesViewModel>(
      create: (context) => RulesViewModel(),
      builder: (context, _) {
        var vm = Provider.of<RulesViewModel>(context, listen: false);

        return AsyncListView(
          loadData: ({filter, offset, take, subfilter}) =>
              vm.load(context, filter: filter, offset: offset, take: take),
          deleteItems: vm.canDelete
              ? <T>(List<T> items) => vm.delete(context, items)
              : null,
          showAddButton: vm.canCreate,
          addItem: () =>
              _edit(context, Rule(direction: SyncDirection.outgoing)),
          editItem: !vm.canEdit
              ? null
              : (ModelBase item, Subfilter? subfilter) => _edit(
                  context,
                  Rule.fromJson((item as RuleListItem).rule.toJson()),
                ),
        );
      },
    );
  }

  Future<bool> _edit(BuildContext context, Rule rule) async {
    return await showSideSheet<bool>(
          context: context,
          builder: (context) => RuleEditDialog(rule: rule),
        ) ??
        false;
  }
}

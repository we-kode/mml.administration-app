import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/federation/rule.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/models/groups/group.dart';
import 'package:mml_admin/view_models/federation/rule.dart';
import 'package:provider/provider.dart';

/// Dialog to create or change a rule.
class RuleEditDialog extends StatelessWidget {
  /// The edited rule.
  final Rule rule;

  /// Initializes the dialog.
  const RuleEditDialog({super.key, required this.rule});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RuleEditViewModel>(
      create: (context) => RuleEditViewModel(rule),
      builder: (context, _) {
        var vm = Provider.of<RuleEditViewModel>(context);
        var locales = AppLocalizations.of(context)!;

        return FormPane(
          title: vm.isNew
              ? locales.createRule
              : vm.isIncoming
              ? locales.editIncomingRule
              : locales.editOutgoingRule,
          onClose: () => Navigator.pop(context, false),
          onSave: () => vm.save(context),
          tabs: [
            if (vm.isNew) (Tab(text: locales.general), _direction(vm, locales)),
            (
              Tab(text: locales.groups),
              SelectionChecklist(
                key: ValueKey(vm.rule.direction),
                label: vm.isIncoming
                    ? locales.ruleGroups
                    : locales.ruleSourceGroups,
                info: vm.isIncoming
                    ? locales.incomingRulesInfo
                    : '${locales.outgoingRulesInfo} ${locales.ruleEmptyMatchesAll}',
                load: vm.getGroups,
                selected: vm.rule.groups,
                onChanged: (items) =>
                    vm.groupsChanged(items.map((e) => e as Group).toList()),
              ),
            ),
            (
              Tab(text: locales.peers),
              SelectionChecklist(
                label: locales.ruleEmptyAllInstances,
                load: () => vm.loadPeers(offset: 0, take: -1),
                selected: vm.rule.peers,
                onChanged: (items) => _replace(vm.rule.peers, items),
              ),
            ),
            (
              Tab(text: locales.genres),
              _criteria(
                locales,
                vm.rule.genres,
                (filter) => vm.loadGenres(filter: filter, take: _take),
              ),
            ),
            (
              Tab(text: locales.albums),
              _criteria(
                locales,
                vm.rule.albums,
                (filter) => vm.loadAlbums(filter: filter, take: _take),
              ),
            ),
            (
              Tab(text: locales.artists),
              _criteria(
                locales,
                vm.rule.artists,
                (filter) => vm.loadArtists(filter: filter, take: _take),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _direction(RuleEditViewModel vm, AppLocalizations locales) {
    return SegmentedButton<int>(
      segments: [
        ButtonSegment(
          value: SyncDirection.outgoing,
          icon: Icon(SyncDirection.icon(SyncDirection.outgoing)),
          label: Text(locales.outgoingRule),
        ),
        ButtonSegment(
          value: SyncDirection.incoming,
          icon: Icon(SyncDirection.icon(SyncDirection.incoming)),
          label: Text(locales.incomingRule),
        ),
      ],
      selected: {vm.rule.direction},
      onSelectionChanged: (selected) => vm.directionChanged(selected.first),
    );
  }

  Widget _criteria<T extends ModelBase>(
    AppLocalizations locales,
    List<T> values,
    Future<ModelList> Function(String? filter) search,
  ) {
    return SelectionChecklist(
      label: locales.ruleEmptyMatchesAll,
      info: locales.ruleInfo,
      search: search,
      selected: values,
      onChanged: (items) => _replace(values, items),
    );
  }

  void _replace<T>(List<T> values, List<ModelBase> items) => values
    ..clear()
    ..addAll(items.cast<T>());
}

/// Number of genres, albums or artists loaded per search.
const int _take = 100;

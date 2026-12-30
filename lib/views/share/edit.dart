import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/common/info_title.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/view_models/share/edit.dart';
import 'package:provider/provider.dart';

/// Dialog to create or edit a rule, which allows the clients of groups to share
/// records.
class ShareRuleEditDialog extends StatelessWidget {
  /// Id of the rule to edit or null to create a new one.
  final String? id;

  /// Initializes the dialog.
  const ShareRuleEditDialog({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ShareRuleEditViewModel>(
      create: (context) => ShareRuleEditViewModel(id),
      builder: (context, _) {
        var vm = Provider.of<ShareRuleEditViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return AsyncContent<bool>(
          load: () => vm.loaded,
          builder: (context, result) {
            if (!result) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => Navigator.pop(context, true),
              );
              return const SizedBox.shrink();
            }

            return Consumer<ShareRuleEditViewModel>(
              builder: (context, vm, _) => FormPane(
                title: id != null
                    ? locales.editShareRule
                    : locales.addShareRule,
                onClose: () => Navigator.pop(context, false),
                onSave: () => vm.save(context),
                tabs: [
                  (Tab(text: locales.general), _general(vm, locales)),
                  (
                    Tab(text: locales.groups),
                    SelectionChecklist(
                      load: () => vm.loadGroups(offset: 0, take: -1),
                      selected: vm.rule.groups,
                      onChanged: (items) => _replace(vm.rule.groups, items),
                    ),
                  ),
                  if (!vm.rule.allRecords) ...[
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
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _general(ShareRuleEditViewModel vm, AppLocalizations locales) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          initialValue: vm.rule.name,
          maxLength: 1000,
          maxLines: null,
          keyboardType: TextInputType.text,
          decoration: InputDecoration(
            labelText: locales.shareRuleName,
            helperText: locales.shareRuleNameHint,
            helperMaxLines: 3,
          ),
          onChanged: (value) => vm.rule.name = value,
        ),
        verticalSpacer,
        WkdSwitchTile(
          contentPadding: EdgeInsets.zero,
          title: InfoTitle(
            title: locales.shareAllRecords,
            info: locales.shareAllRecordsInfo,
          ),
          value: vm.rule.allRecords,
          onChanged: vm.setAllRecords,
        ),
      ],
    );
  }

  Widget _criteria<T extends ModelBase>(
    AppLocalizations locales,
    List<T> values,
    Future<ModelList> Function(String? filter) search,
  ) {
    return SelectionChecklist(
      label: locales.ruleEmptyMatchesAll,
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

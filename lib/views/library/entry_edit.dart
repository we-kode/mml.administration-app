import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/forms/area_form.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/components/library/record_references.dart';
import 'package:mml_admin/components/library/reference_list.dart';
import 'package:mml_admin/extensions/library_labels.dart';
import 'package:mml_admin/extensions/required_label.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/id3_tag_filter.dart';
import 'package:mml_admin/models/library/library_entry.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/models/share_rule.dart';
import 'package:mml_admin/services/federation.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/services/share.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/inline_status_kind.dart';
import 'package:mml_admin/types/library_section.dart';
import 'package:mml_admin/types/permissions.dart';
import 'package:mml_admin/view_models/library/entry_edit.dart';
import 'package:mml_admin/view_models/share_rules/overview.dart';
import 'package:mml_admin/view_models/sync/overview.dart';
import 'package:mml_admin/view_models/sync/rules.dart';
import 'package:mml_admin/views/share_rules/edit.dart';
import 'package:mml_admin/views/sync/rule.dart';
import 'package:provider/provider.dart';

/// Form of a genre, artist or album with the records and rules using it as
/// tabs, as far as the admin may see them.
class LibraryEntryEditDialog extends StatelessWidget {
  /// The section of the entry.
  final LibrarySection section;

  /// Id of the entry or null to add one.
  final String? id;

  /// View model of the form, created by the form if not set.
  final LibraryEntryEditViewModel? viewModel;

  /// Initializes the form.
  const LibraryEntryEditDialog({
    super.key,
    required this.section,
    required this.id,
    this.viewModel,
  });

  static bool _can(String permission) =>
      PermissionService.getInstance().can([permission]);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LibraryEntryEditViewModel>(
      create: (context) =>
          (viewModel ?? LibraryEntryEditViewModel(section, id))..init(context),
      builder: (context, _) => Consumer<LibraryEntryEditViewModel>(
        builder: (context, vm, _) {
          var locales = AppLocalizations.of(context)!;
          var entry = vm.entry;
          return Form(
            key: vm.formKey,
            child: FormPane(
              title: id == null
                  ? locales.libraryCreate(section)
                  : locales.libraryForm(section, editable: vm.canEdit),
              readOnly: !vm.canEdit,
              onClose: () => Navigator.pop(context, false),
              onSave: entry == null ? null : () => vm.save(context),
              tabs: entry == null ? [] : _tabs(context, vm, entry),
              child: entry == null
                  ? const Center(child: CircularProgressIndicator())
                  : null,
            ),
          );
        },
      ),
    );
  }

  List<(Tab, Widget)> _tabs(
    BuildContext context,
    LibraryEntryEditViewModel vm,
    LibraryEntry entry,
  ) {
    var locales = AppLocalizations.of(context)!;
    return [
      (Tab(text: locales.general), _general(context, vm, entry)),
      if (entry.records > 0 && _can(Permissions.recordsView))
        (Tab(text: locales.records), RecordReferences(filter: _recordFilter)),
      if (entry.shareRules > 0 && _can(Permissions.shareRulesView))
        (Tab(text: locales.permissionAreaShareRules), _shareRules(context)),
      if (entry.syncRules > 0 && _can(Permissions.federationRulesView))
        (Tab(text: locales.permissionAreaFederationRules), _syncRules(context)),
    ];
  }

  ID3TagFilter get _recordFilter => switch (section) {
    LibrarySection.genres => ID3TagFilter(genres: [id!]),
    LibrarySection.artists => ID3TagFilter(artists: [id!]),
    _ => ID3TagFilter(albums: [id!]),
  };

  Widget _general(
    BuildContext context,
    LibraryEntryEditViewModel vm,
    LibraryEntry entry,
  ) {
    var locales = AppLocalizations.of(context)!;
    var hidden =
        (entry.records > 0 && !_can(Permissions.recordsView)) ||
        (entry.shareRules > 0 && !_can(Permissions.shareRulesView)) ||
        (entry.syncRules > 0 && !_can(Permissions.federationRulesView));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TagField(
          label: locales.libraryName.required,
          value: vm.name,
          load: vm.loadNames,
          enabled: vm.canEdit,
          validator: (value) => vm.withBackendErrors(
            LibraryEntryEditViewModel.nameField,
            value?.trim().isEmpty ?? true ? locales.invalidLibraryName : null,
          ),
          onChanged: (value) {
            vm.clearBackendErrors(LibraryEntryEditViewModel.nameField);
            vm.name = value;
          },
          onSubmitted: () => vm.save(context),
        ),
        if (id != null) ...[
          FormSectionTitle(locales.usage),
          Text(locales.entryUsage(entry)),
        ],
        if (hidden) ...[
          const SizedBox(height: WkdSpace.s2),
          InlineStatus(text: locales.usageHidden, kind: InlineStatusKind.info),
        ],
      ],
    );
  }

  Widget _shareRules(BuildContext context) => ReferenceList(
    load: (offset, take) => ShareService.getInstance().getRules(
      null,
      offset,
      take,
      reference: (section, id!),
    ),
    onOpen: !_can(Permissions.shareRulesEdit)
        ? null
        : (item) => showAreaForm(
            context: context,
            route: ShareRulesViewModel.route,
            itemId: item.getIdentifier(),
            builder: (context) =>
                ShareRuleEditDialog(id: (item as ShareRule).id),
          ),
  );

  Widget _syncRules(BuildContext context) => ReferenceList(
    load: (offset, take) async {
      var locales = AppLocalizations.of(context)!;
      var rules = await FederationService.getInstance().getRules(
        reference: (section, id!),
      );
      return ModelList(
        [for (var rule in rules) RuleListItem(rule, locales)],
        0,
        rules.length,
      );
    },
    onOpen: !_can(Permissions.federationRulesEdit)
        ? null
        : (item) => showAreaForm(
            context: context,
            route: SyncOverviewViewModel.route,
            section: SyncSection.rules,
            itemId: item.getIdentifier(),
            builder: (context) =>
                RuleEditDialog(rule: (item as RuleListItem).rule),
          ),
  );
}

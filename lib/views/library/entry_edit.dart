import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/components/federation/rule_list_item.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/forms/area_form.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/components/library/record_references.dart';
import 'package:mml_admin/components/library/reference_list.dart';
import 'package:mml_admin/extensions/library/library_labels.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/library/library_entry.dart';
import 'package:mml_admin/models/share/share_rule.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';
import 'package:mml_admin/types/library/library_section.dart';
import 'package:mml_admin/view_models/library/entry_edit.dart';
import 'package:mml_admin/view_models/share/overview.dart';
import 'package:mml_admin/view_models/federation/overview.dart';
import 'package:mml_admin/views/share/edit.dart';
import 'package:mml_admin/views/federation/rule.dart';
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
      if (entry.records > 0 && vm.canViewRecords)
        (Tab(text: locales.records), RecordReferences(load: vm.loadRecords)),
      if (entry.shareRules > 0 && vm.canViewShareRules)
        (Tab(text: locales.permissionAreaShareRules), _shareRules(context, vm)),
      if (entry.syncRules > 0 && vm.canViewSyncRules)
        (
          Tab(text: locales.permissionAreaFederationRules),
          _syncRules(context, vm),
        ),
    ];
  }

  Widget _general(
    BuildContext context,
    LibraryEntryEditViewModel vm,
    LibraryEntry entry,
  ) {
    var locales = AppLocalizations.of(context)!;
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
        if (vm.hasHiddenUsage) ...[
          const SizedBox(height: WkdSpace.s2),
          InlineStatus(text: locales.usageHidden, kind: InlineStatusKind.info),
        ],
      ],
    );
  }

  Widget _shareRules(BuildContext context, LibraryEntryEditViewModel vm) =>
      ReferenceList(
        load: vm.loadShareRules,
        onOpen: !vm.canEditShareRules
            ? null
            : (item) => showAreaForm(
                context: context,
                route: ShareRulesViewModel.route,
                itemId: item.getIdentifier(),
                builder: (context) =>
                    ShareRuleEditDialog(id: (item as ShareRule).id),
              ),
      );

  Widget _syncRules(BuildContext context, LibraryEntryEditViewModel vm) =>
      ReferenceList(
        load: (_, _) => vm.loadSyncRules(AppLocalizations.of(context)!),
        onOpen: !vm.canEditSyncRules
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

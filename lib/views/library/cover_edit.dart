import 'dart:typed_data';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/cover_image.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/library/cover_frame.dart';
import 'package:mml_admin/components/library/record_references.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/extensions/library_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/theme/wkd_size.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/library_section.dart';
import 'package:mml_admin/types/permissions.dart';
import 'package:mml_admin/view_models/library/cover_actions.dart';
import 'package:mml_admin/view_models/library/cover_edit.dart';
import 'package:mml_admin/views/library/cover_design_dialog.dart';
import 'package:provider/provider.dart';

/// Form of a cover with its image and name, the records using it and the
/// genres, artists and albums it is the default of.
class CoverEditDialog extends StatelessWidget {
  /// Id of the cover or null to create one.
  final String? id;

  /// View model of the form, created by the form if not set.
  final CoverEditViewModel? viewModel;

  /// Initializes the form.
  const CoverEditDialog({super.key, required this.id, this.viewModel});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CoverEditViewModel>(
      create: (context) => (viewModel ?? CoverEditViewModel(id))..init(context),
      builder: (context, _) => Consumer<CoverEditViewModel>(
        builder: (context, vm, _) {
          var locales = AppLocalizations.of(context)!;
          var cover = vm.cover;
          return Form(
            key: vm.formKey,
            child: FormPane(
              title: id == null
                  ? locales.createCover
                  : locales.libraryForm(
                      LibrarySection.covers,
                      editable: vm.canEdit,
                    ),
              readOnly: !vm.canEdit,
              onClose: () => Navigator.pop(context, false),
              onSave: cover == null ? null : () => vm.save(context),
              tabs: cover == null ? [] : _tabs(context, vm, cover),
              child: cover == null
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
    CoverEditViewModel vm,
    Cover cover,
  ) {
    var locales = AppLocalizations.of(context)!;
    return [
      (
        Tab(text: locales.general),
        // The context below the form reports the changes made without typing.
        Builder(builder: (context) => _general(context, vm, cover)),
      ),
      if (cover.records > 0 &&
          PermissionService.getInstance().can([Permissions.recordsView]))
        (Tab(text: locales.records), RecordReferences(cover: cover.fileName)),
      _defaults(locales, vm, LibrarySection.genres, cover.genres),
      _defaults(locales, vm, LibrarySection.artists, cover.artists),
      _defaults(locales, vm, LibrarySection.albums, cover.albums),
    ];
  }

  (Tab, Widget) _defaults<T extends ModelBase>(
    AppLocalizations locales,
    CoverEditViewModel vm,
    LibrarySection section,
    List<T> values,
  ) => (
    Tab(text: locales.librarySection(section).$1),
    SelectionChecklist(
      label: locales.coverDefaultInfo,
      search: (filter) => vm.loadValues(section, filter),
      selected: values,
      editable: vm.canEdit,
      onChanged: (items) => vm.replaceValues(values, items),
    ),
  );

  Widget _general(BuildContext context, CoverEditViewModel vm, Cover cover) {
    var locales = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormField<Uint8List>(
          enabled: vm.canEdit,
          validator: (_) => vm.hasImage ? null : locales.invalidCoverMissing,
          builder: (field) => Column(
            spacing: WkdSpace.s1,
            children: [
              CoverFrame(
                image: vm.image != null
                    ? Image.memory(vm.image!, fit: BoxFit.cover)
                    : cover.fileName.isNotEmpty
                    ? CoverImage(cover.fileName, fit: BoxFit.cover)
                    : null,
                size: WkdSize.dropdown,
                actions: _imageActions(context, vm),
              ),
              if (field.hasError)
                Text(
                  field.errorText!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
            ],
          ),
        ),
        verticalSpacer,
        TextFormField(
          initialValue: cover.name,
          enabled: vm.canEdit,
          maxLength: 1000,
          decoration: InputDecoration(
            labelText: locales.libraryName,
            hintText: cover.description,
            // The name shown in the list without an own one stays visible.
            floatingLabelBehavior: cover.description?.isEmpty ?? true
                ? null
                : FloatingLabelBehavior.always,
          ),
          onChanged: (value) => cover.name = value,
        ),
        if (id != null) ...[
          FormSectionTitle(locales.usage),
          Text(locales.coverUsage(cover)),
        ],
      ],
    );
  }

  List<(IconData, String, VoidCallback)> _imageActions(
    BuildContext context,
    CoverEditViewModel vm,
  ) {
    var locales = AppLocalizations.of(context)!;
    return [
      if (vm.hasImage)
        (
          Symbols.download,
          locales.download,
          () => CoverActions.download(locales, vm.cover!, image: vm.image),
        ),
      if (vm.canEdit)
        (
          Symbols.upload,
          locales.uploadImage,
          () async {
            if (await vm.pickImage(locales) && context.mounted) {
              FormPane.markChanged(context);
            }
          },
        ),
      if (vm.canEdit &&
          (AiService.getInstance().status.value?.coverDesign ?? false))
        (
          Symbols.auto_awesome,
          locales.coverAi,
          () async {
            var image = await showDialog<Uint8List>(
              context: context,
              barrierDismissible: false,
              builder: (context) => const CoverDesignDialog(),
            );
            if (image != null) {
              vm.setImage(image);
              if (context.mounted) {
                FormPane.markChanged(context);
              }
            }
          },
        ),
    ];
  }
}

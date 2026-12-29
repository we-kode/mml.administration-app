import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/selection_checklist.dart';
import 'package:mml_admin/components/upload/upload_backup_fields.dart';
import 'package:mml_admin/extensions/required_label.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/backup/upload_backup.dart';
import 'package:mml_admin/models/group.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/tagging.dart';
import 'package:mml_admin/view_models/records/overview.dart';
import 'package:mml_admin/view_models/records/upload.dart';
import 'package:mml_admin/view_models/upload/upload_backup.dart';

/// Form, shown in a side sheet, which starts a tagging session in two steps:
/// the source folder with the date of its records and their groups.
class TaggingStartDialog extends StatefulWidget {
  /// View model with the groups; tests pass their own.
  final RecordsUploadDialogViewModel? viewModel;

  /// View model of the backup; tests pass their own.
  final UploadBackupViewModel? backup;

  /// Returns the folder shown first; tests pass their own.
  final Future<String?> Function()? lastFolder;

  /// Starts the session; tests pass their own.
  final Future<void> Function(
    String folder,
    List<String> groups,
    DateTime? date,
    UploadBackup? backup,
  )?
  onStart;

  /// Initializes the form.
  const TaggingStartDialog({
    super.key,
    this.viewModel,
    this.backup,
    this.lastFolder,
    this.onStart,
  });

  /// Shows the form above everything.
  static Future<void> show() => showSideSheet(
    context: RouterService.getInstance().navigatorKey.currentContext!,
    modal: true,
    builder: (_) => const TaggingStartDialog(),
  );

  @override
  State<TaggingStartDialog> createState() => _TaggingStartDialogState();
}

class _TaggingStartDialogState extends State<TaggingStartDialog> {
  late final RecordsUploadDialogViewModel _vm =
      widget.viewModel ?? RecordsUploadDialogViewModel();
  late final UploadBackupViewModel _backup =
      widget.backup ?? UploadBackupViewModel();
  final TextEditingController _folder = TextEditingController();
  late final Future<bool> _loading = _load();
  bool _usesFileDate = false;

  Future<bool> _load() async {
    _folder.text =
        await (widget.lastFolder ??
            TaggingService.getInstance().lastFolder)() ??
        '';
    await _backup.load();
    return _vm.load();
  }

  @override
  void dispose() {
    _folder.dispose();
    _vm.dispose();
    _backup.dispose();
    super.dispose();
  }

  Future<void> _pick(BuildContext context) async {
    var folder = await RecordsViewModel.pick(
      () => getDirectoryPath(
        initialDirectory: _folder.text.isEmpty ? null : _folder.text,
        confirmButtonText: AppLocalizations.of(context)!.taggingChooseSource,
      ),
    );
    if (folder != null && context.mounted) {
      _folder.text = folder;
      FormPane.markChanged(context);
    }
  }

  void _start() {
    var start = widget.onStart ?? TaggingService.getInstance().start;
    unawaited(
      start(
        _folder.text,
        [for (var group in _vm.selectedGroups) group.id!],
        _usesFileDate ? null : DateTime.now(),
        _backup.request,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return FutureBuilder(
      future: _loading,
      builder: (context, snapshot) => FormPane(
        key: ValueKey(snapshot.hasData),
        title: locales.taggingNew,
        saveLabel: locales.taggingStart,
        requireChange: false,
        stepped: true,
        onClose: () => Navigator.pop(context),
        onSave: snapshot.hasData ? _start : null,
        tabs: !snapshot.hasData
            ? []
            : [
                (
                  Tab(text: locales.taggingSource),
                  Builder(builder: (context) => _general(context, locales)),
                ),
                (
                  Tab(text: locales.groups),
                  SelectionChecklist(
                    label: locales.selectGroups,
                    load: () async =>
                        ModelList(_vm.groups, 0, _vm.groups.length),
                    selected: _vm.selectedGroups,
                    editable: _vm.canAssignGroups,
                    onChanged: (items) =>
                        _vm.selectedGroups = items.cast<Group>(),
                  ),
                ),
              ],
        child: snapshot.hasData
            ? null
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _general(BuildContext context, AppLocalizations locales) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextFormField(
        controller: _folder,
        readOnly: true,
        onTap: () => _pick(context),
        decoration: InputDecoration(
          labelText: locales.taggingSource.required,
          suffixIcon: IconButton(
            onPressed: () => _pick(context),
            icon: const Icon(Symbols.folder_open),
            tooltip: locales.taggingChooseSource,
          ),
        ),
        autovalidateMode: AutovalidateMode.always,
        validator: (value) =>
            (value ?? '').isEmpty ? locales.taggingSourceMissing : null,
      ),
      FormSectionTitle(locales.taggingDate),
      SegmentedButton<bool>(
        segments: [
          ButtonSegment(value: false, label: Text(locales.taggingDateSession)),
          ButtonSegment(value: true, label: Text(locales.taggingDateFile)),
        ],
        selected: {_usesFileDate},
        onSelectionChanged: (selected) =>
            setState(() => _usesFileDate = selected.single),
      ),
      if (_backup.isAvailable) ...[
        FormSectionTitle(locales.backup),
        UploadBackupFields(viewModel: _backup),
      ],
    ],
  );
}

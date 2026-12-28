import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/components/forms/tag_field.dart';
import 'package:mml_admin/extensions/library_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/library/library_entry.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/services/library.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/types/library_section.dart';
import 'package:mml_admin/view_models/backend_errors.dart';

/// View model of the form of a genre, artist or album.
class LibraryEntryEditViewModel extends ChangeNotifier with BackendErrors {
  /// The section of the entry.
  final LibrarySection section;

  /// Id of the entry or null to add one.
  final String? id;

  final LibraryService _service;

  /// Key of the [errors] of the name.
  static const String nameField = 'Name';

  /// Key of the form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// The entry or null, until it is loaded.
  LibraryEntry? entry;

  /// The entered name.
  String name = '';

  /// Initializes the view model with the [service] to use.
  LibraryEntryEditViewModel(this.section, this.id, {LibraryService? service})
    : _service = service ?? LibraryService.getInstance();

  /// Whether the name can be changed.
  bool get canEdit => PermissionService.getInstance().can([
    id == null ? section.create : section.edit,
  ]);

  /// Loads the entry.
  Future<bool> init(BuildContext context) => loadForm(context, () async {
    entry = id == null
        ? LibraryEntry(id: '', name: '')
        : await _service.get(section, id!);
    name = entry!.name;
    notifyListeners();
  });

  /// Returns the other entries of the section, whose names contain the [text].
  Future<ModelList> loadNames(String text) async {
    var entries = await _service.list(
      section,
      filter: text,
      take: suggestionsTake,
    );
    var others = [
      for (var entry in entries.whereType<LibraryEntry>())
        if (entry.id != id) entry,
    ];
    return ModelList(others, 0, others.length);
  }

  /// Saves the name. If another entry has it already, merging both is
  /// offered.
  Future<void> save(BuildContext context) async {
    var locales = AppLocalizations.of(context)!;
    var nav = Navigator.of(context);
    var route = ModalRoute.of(context);
    LibraryEntry? existing;
    var done = await saveForm(
      formKey,
      () async => existing = id == null
          ? await _service.create(section, name.trim())
          : await _service.rename(section, id!, name.trim()),
    );
    if (!done) {
      return;
    }

    if (existing == null) {
      nav.pop(true);
      return;
    }

    if (id == null) {
      errors[nameField] = [locales.libraryNameExists];
      formKey.currentState?.validate();
      return;
    }

    if (!context.mounted || !await _confirmMerge(context, existing!)) {
      return;
    }

    try {
      await _service.merge(section, id!, existing!.id);
    } catch (_) {
      // Errors are shown by the api service.
      return;
    }

    // Saved forms stay open, but the entry of this one does not exist anymore.
    nav.pop(true);
    if (route?.isCurrent ?? false) {
      nav.pop();
    }
  }

  Future<bool> _confirmMerge(BuildContext context, LibraryEntry target) {
    var locales = AppLocalizations.of(context)!;
    var source = entry!;
    return showConfirmDialog(
      context,
      title: locales.mergeQuestion(target.name),
      message: [
        locales.mergeMessage(
          source.name,
          target.name,
          locales.entryUsage(source),
        ),
        if (source.shareRules + source.syncRules > 0)
          locales.mergeRulesHint(source.name, target.name),
      ].join('\n\n'),
      action: locales.merge,
    );
  }
}

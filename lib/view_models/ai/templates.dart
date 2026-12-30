import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_prompt_template.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/ai/template_item.dart';
import 'package:mml_admin/views/ai/prompt_dialog.dart';

/// View model of the list of prompt templates.
class AiTemplatesViewModel extends ChangeNotifier {
  final AiService _service;

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether templates can be created.
  bool get canCreate => _permissions.can([Permissions.aiTemplatesCreate]);

  /// Whether templates can be changed.
  bool get canEdit => _permissions.can([Permissions.aiTemplatesEdit]);

  /// Whether templates can be deleted.
  bool get canDelete => _permissions.can([Permissions.aiTemplatesDelete]);

  /// Initializes the view model with the [service] to use.
  AiTemplatesViewModel({AiService? service})
    : _service = service ?? AiService.getInstance();

  /// Loads the templates whose name or prompt contains the [filter].
  Future<ModelList> load({
    String? filter,
    int? offset,
    int? take,
    dynamic subfilter,
  }) async {
    var search = filter?.trim().toLowerCase() ?? '';
    var items = (await _service.templates())
        .where(
          (t) =>
              search.isEmpty ||
              t.name.toLowerCase().contains(search) ||
              t.prompt.toLowerCase().contains(search),
        )
        .map(AiTemplateItem.new)
        .toList();
    return ModelList(items, 0, items.length);
  }

  /// Opens the [template] to change or, if null, to create a template.
  /// Built-in templates are only shown. Returns whether the template was
  /// saved.
  Future<bool> edit(BuildContext context, [AiPromptTemplate? template]) async {
    var saved = await showSideSheet<bool>(
      context: context,
      reopen: template != null,
      builder: (context) => PromptDialog(
        template: template ?? AiPromptTemplate(),
        readOnly: template?.builtIn ?? false,
        onSave: _save,
      ),
    );
    return saved ?? false;
  }

  Future<bool> _save(AiPromptTemplate template) async {
    try {
      await _service.saveTemplate(template);
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return false;
    }
  }

  /// Removes the templates of the [items] after the admin confirmed it.
  /// Built-in templates are kept.
  Future<bool> delete<T>(BuildContext context, List<T> items) async {
    var templates = items
        .whereType<AiTemplateItem>()
        .where((item) => !item.template.builtIn)
        .toList();
    if (templates.isEmpty ||
        !await showDeleteDialog(
          context,
          message: AppLocalizations.of(context)!.aiDeleteTemplatesQuestion,
        )) {
      return false;
    }

    try {
      for (var item in templates) {
        await _service.deleteTemplate(item.template.templateId!);
      }
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return true;
    }
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_genre_setting.dart';
import 'package:mml_admin/models/ai/ai_prompt_template.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/types/permissions.dart';
import 'package:mml_admin/view_models/ai/genre_item.dart';
import 'package:mml_admin/views/ai/genre_dialog.dart';

/// View model of the list of genres and how their records are transcribed
/// and prepared.
class AiGenresViewModel extends ChangeNotifier {
  final AiService _service;

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether the settings of a genre can be changed.
  bool get canEdit => _permissions.can([Permissions.aiGenresEdit]);

  /// Notifies when the genres should be loaded again.
  final ValueNotifier<int> refresh = ValueNotifier(0);

  /// The templates loaded with the genres.
  List<AiPromptTemplate> templates = [];

  /// Initializes the view model with the [service] to use.
  AiGenresViewModel({AiService? service})
    : _service = service ?? AiService.getInstance();

  @override
  void dispose() {
    refresh.dispose();
    super.dispose();
  }

  /// Loads the genres whose name contains the [filter]. The records without
  /// genre are named with the [locales].
  Future<ModelList> load(
    AppLocalizations locales, {
    String? filter,
    int? offset,
    int? take,
    dynamic subfilter,
  }) async {
    templates = await _service.templates();
    var search = filter?.trim().toLowerCase() ?? '';
    var items = (await _service.genres())
        .map((g) => g..genreName ??= locales.aiWithoutGenre)
        .where(
          (g) => search.isEmpty || g.genreName!.toLowerCase().contains(search),
        )
        .map(
          (g) => AiGenreItem(g, templates, (value) => setTranscribe(g, value)),
        )
        .toList();
    return ModelList(items, 0, items.length);
  }

  /// Switches the transcription of the genre of the [setting].
  Future<void> setTranscribe(AiGenreSetting setting, bool value) async {
    setting.transcribe = value;
    await _save(setting);
  }

  /// Edits how the text of the genre of the [setting] is prepared. Returns
  /// whether it was saved.
  Future<bool> edit(BuildContext context, AiGenreSetting setting) async {
    var result = await showSideSheet<AiGenreSetting>(
      context: context,
      builder: (context) =>
          AiGenreDialog(setting: setting, templates: templates),
    );
    if (result == null) {
      return false;
    }

    return _save(result);
  }

  Future<bool> _save(AiGenreSetting setting) async {
    try {
      await _service.saveGenre(setting);
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return false;
    } finally {
      refresh.value++;
    }
  }
}

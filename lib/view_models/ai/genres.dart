import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_genre_setting.dart';
import 'package:mml_admin/models/ai/ai_prompt_template.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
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

  /// The last loaded settings, by which an open form knows the current state
  /// of the switch in the list.
  List<AiGenreSetting> _settings = [];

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
    _settings = await _service.genres();
    var items = _settings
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
    refresh.value++;
  }

  /// Edits how the text of the genre of the [setting] is prepared. Returns
  /// whether it was saved.
  Future<bool> edit(BuildContext context, AiGenreSetting setting) async {
    var saved = await showSideSheet<bool>(
      context: context,
      reopen: true,
      builder: (context) => AiGenreDialog(
        setting: setting,
        templates: templates,
        onSave: (changed) => _save(
          changed
            ..transcribe =
                _settings
                    .where((s) => s.genreId == changed.genreId)
                    .firstOrNull
                    ?.transcribe ??
                changed.transcribe,
        ),
      ),
    );
    return saved ?? false;
  }

  Future<bool> _save(AiGenreSetting setting) async {
    try {
      await _service.saveGenre(setting);
      return true;
    } catch (_) {
      // Errors are shown by the api service.
      return false;
    }
  }
}

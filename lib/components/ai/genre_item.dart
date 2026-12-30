import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/wkd_switch.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_genre_setting.dart';
import 'package:mml_admin/models/ai/ai_prompt_template.dart';
import 'package:mml_admin/models/common/model_base.dart';

/// The AI setting of a genre shown in the list of genres with a switch, which
/// activates the transcription.
class AiGenreItem extends ModelBase {
  /// The shown setting.
  final AiGenreSetting setting;

  /// The templates, to name the template of the [setting].
  final List<AiPromptTemplate> templates;

  /// Called when the transcription is switched on or off.
  final ValueChanged<bool> onTranscribeChanged;

  /// Initializes the item.
  AiGenreItem(this.setting, this.templates, this.onTranscribeChanged)
    : super(isDeletable: false);

  /// The template of the [setting] or null if it uses none or it was removed.
  AiPromptTemplate? get template =>
      templates.where((t) => t.templateId == setting.templateId).firstOrNull;

  @override
  String getDisplayDescription() => setting.genreName ?? '';

  @override
  dynamic getIdentifier() => setting.genreId;

  @override
  String? getSubtitle(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    if (!setting.transcribe) {
      return locales.aiNotTranscribed;
    }

    return template?.name ??
        (setting.customPrompt?.trim().isNotEmpty ?? false
            ? locales.aiCustomPrompt
            : locales.aiNoPrompt);
  }

  @override
  Icon? getPrefixIcon(BuildContext context) => const Icon(Symbols.genres);

  @override
  Widget? getMetadataWidget(BuildContext context) {
    return Tooltip(
      message: AppLocalizations.of(context)!.aiTranscribe,
      child: WkdSwitch(
        value: setting.transcribe,
        onChanged: onTranscribeChanged,
      ),
    );
  }
}

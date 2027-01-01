import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_genre_setting.dart';
import 'package:mml_admin/models/ai/ai_prompt_template.dart';
import 'package:mml_admin/types/ai/ai_prompt_mode.dart';
import 'package:mml_admin/types/ai/ai_title_mode.dart';
import 'package:mml_admin/views/ai/prompt_fields.dart';

/// Form, shown in a side sheet, to select how the transcripts of a genre are prepared: only
/// transcribed, with a template or with an own prompt. Returns true after
/// the setting was saved.
class AiGenreDialog extends StatefulWidget {
  /// Value of the selection, which uses the own prompt.
  static const String customPrompt = 'custom';

  /// The edited setting, which is not changed.
  final AiGenreSetting setting;

  /// The templates to select from.
  final List<AiPromptTemplate> templates;

  /// Saves the changed setting and returns whether it was saved.
  final Future<bool> Function(AiGenreSetting setting) onSave;

  /// Initializes the form.
  const AiGenreDialog({
    super.key,
    required this.setting,
    required this.templates,
    required this.onSave,
  });

  @override
  State<AiGenreDialog> createState() => _AiGenreDialogState();
}

class _AiGenreDialogState extends State<AiGenreDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _prompt = TextEditingController(
    text: widget.setting.customPrompt ?? '',
  );
  late bool _summarize = widget.setting.customMode == AiPromptMode.summarize;
  late String? _selection = _initialSelection();
  late int? _titleMode = widget.setting.titleMode;

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  String? _initialSelection() {
    var setting = widget.setting;
    if (widget.templates.any((t) => t.templateId == setting.templateId)) {
      return setting.templateId;
    }

    return setting.customPrompt?.trim().isNotEmpty ?? false
        ? AiGenreDialog.customPrompt
        : null;
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var custom = _selection == AiGenreDialog.customPrompt;

    return Form(
      key: _formKey,
      child: FormPane(
        title: locales.aiEditGenre,
        onClose: () => Navigator.pop(context),
        onSave: _save,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              initialValue: widget.setting.genreName ?? locales.aiWithoutGenre,
              readOnly: true,
              decoration: InputDecoration(labelText: locales.genre),
            ),
            verticalSpacer,
            DropdownButtonFormField<String?>(
              initialValue: _selection,
              isExpanded: true,
              decoration: InputDecoration(labelText: locales.aiPreparation),
              items: [
                DropdownMenuItem(value: null, child: Text(locales.aiNoPrompt)),
                for (var template in widget.templates)
                  DropdownMenuItem(
                    value: template.templateId,
                    child: Text(template.name, overflow: TextOverflow.ellipsis),
                  ),
                DropdownMenuItem(
                  value: AiGenreDialog.customPrompt,
                  child: Text(locales.aiCustomPrompt),
                ),
              ],
              onChanged: _select,
            ),
            if (custom) ...[
              verticalSpacer,
              PromptFields(
                prompt: _prompt,
                summarize: _summarize,
                onSummarizeChanged: (value) =>
                    setState(() => _summarize = value),
              ),
            ],
            if (_titleMode != null) ...[
              verticalSpacer,
              DropdownButtonFormField<int>(
                key: ValueKey(_titleMode),
                initialValue: _titleMode,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: locales.aiTitleMode,
                  helperText: _titleMode == AiTitleMode.beginning
                      ? locales.aiTitleModeBeginningInfo
                      : locales.aiTitleModeContentInfo,
                  helperMaxLines: 3,
                ),
                items: [
                  DropdownMenuItem(
                    value: AiTitleMode.beginning,
                    child: Text(locales.aiTitleModeBeginning),
                  ),
                  DropdownMenuItem(
                    value: AiTitleMode.content,
                    child: Text(locales.aiTitleModeContent),
                  ),
                ],
                onChanged: (value) => setState(() => _titleMode = value),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Selects the preparation. The built-in templates also select the title,
  /// which fits their content: the first line of songs and poems, the topic
  /// of speeches.
  void _select(String? value) {
    var template = widget.templates
        .where((t) => t.templateId == value && t.builtIn)
        .firstOrNull;
    setState(() {
      _selection = value;
      if (_titleMode != null && template != null) {
        _titleMode = template.mode == AiPromptMode.format
            ? AiTitleMode.beginning
            : AiTitleMode.content;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    var setting = widget.setting;
    var custom = _selection == AiGenreDialog.customPrompt;
    var saved = await widget.onSave(
      AiGenreSetting(
        genreId: setting.genreId,
        genreName: setting.genreName,
        transcribe: setting.transcribe,
        templateId: custom ? null : _selection,
        customPrompt: custom ? _prompt.text.trim() : null,
        customMode: _summarize ? AiPromptMode.summarize : AiPromptMode.format,
        titleMode: _titleMode,
      ),
    );
    if (saved && mounted) {
      Navigator.pop(context, true);
    }
  }
}

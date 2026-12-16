import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_genre_setting.dart';
import 'package:mml_admin/models/ai/ai_prompt_template.dart';
import 'package:mml_admin/types/ai_prompt_mode.dart';
import 'package:mml_admin/views/ai/prompt_fields.dart';

/// Dialog to select how the transcripts of a genre are prepared: only
/// transcribed, with a template or with an own prompt. Returns the changed
/// setting or null if cancelled.
class AiGenreDialog extends StatefulWidget {
  /// Value of the selection, which uses the own prompt.
  static const String customPrompt = 'custom';

  /// The edited setting, which is not changed.
  final AiGenreSetting setting;

  /// The templates to select from.
  final List<AiPromptTemplate> templates;

  /// Initializes the dialog.
  const AiGenreDialog({
    super.key,
    required this.setting,
    required this.templates,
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

    return AlertDialog(
      title: Text(widget.setting.genreName ?? locales.aiWithoutGenre),
      content: SizedBox(
        width: 640,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String?>(
                  initialValue: _selection,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: locales.aiPreparation),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(locales.aiNoPrompt),
                    ),
                    for (var template in widget.templates)
                      DropdownMenuItem(
                        value: template.templateId,
                        child: Text(
                          template.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    DropdownMenuItem(
                      value: AiGenreDialog.customPrompt,
                      child: Text(locales.aiCustomPrompt),
                    ),
                  ],
                  onChanged: (value) => setState(() => _selection = value),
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
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(locales.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) {
              return;
            }

            var setting = widget.setting;
            Navigator.pop(
              context,
              AiGenreSetting(
                genreId: setting.genreId,
                genreName: setting.genreName,
                transcribe: setting.transcribe,
                templateId: custom ? null : _selection,
                customPrompt: custom ? _prompt.text.trim() : null,
                customMode: _summarize
                    ? AiPromptMode.summarize
                    : AiPromptMode.format,
              ),
            );
          },
          child: Text(locales.save),
        ),
      ],
    );
  }
}

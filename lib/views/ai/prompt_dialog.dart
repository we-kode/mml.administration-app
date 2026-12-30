import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_prompt_template.dart';
import 'package:mml_admin/types/ai/ai_prompt_mode.dart';
import 'package:mml_admin/views/ai/prompt_fields.dart';

/// Form, shown in a side sheet, to edit a prompt template. Returns true after
/// the template was saved.
class PromptDialog extends StatefulWidget {
  /// The edited template.
  final AiPromptTemplate template;

  /// Whether the template is only shown, as built-in templates are.
  final bool readOnly;

  /// Saves the edited template and returns whether it was saved.
  final Future<bool> Function(AiPromptTemplate template) onSave;

  /// Initializes the form.
  const PromptDialog({
    super.key,
    required this.template,
    required this.onSave,
    this.readOnly = false,
  });

  @override
  State<PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<PromptDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.template.name);
  late final _prompt = TextEditingController(text: widget.template.prompt);
  late bool _summarize = widget.template.mode == AiPromptMode.summarize;

  @override
  void dispose() {
    _name.dispose();
    _prompt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;

    return Form(
      key: _formKey,
      child: FormPane(
        title: widget.readOnly
            ? locales.aiShowTemplate
            : widget.template.templateId == null
            ? locales.aiAddTemplate
            : locales.aiEditTemplate,
        readOnly: widget.readOnly,
        onClose: () => Navigator.pop(context),
        onSave: _save,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              readOnly: widget.readOnly,
              maxLength: 100,
              decoration: InputDecoration(
                labelText: locales.aiTemplateName.required,
              ),
              validator: (value) =>
                  (value?.trim().isEmpty ?? true) ? locales.aiRequired : null,
            ),
            verticalSpacer,
            PromptFields(
              prompt: _prompt,
              summarize: _summarize,
              onSummarizeChanged: widget.readOnly
                  ? null
                  : (value) => setState(() => _summarize = value),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    var saved = await widget.onSave(
      AiPromptTemplate(
        templateId: widget.template.templateId,
        name: _name.text.trim(),
        prompt: _prompt.text.trim(),
        mode: _summarize ? AiPromptMode.summarize : AiPromptMode.format,
      ),
    );
    if (saved && mounted) {
      Navigator.pop(context, true);
    }
  }
}

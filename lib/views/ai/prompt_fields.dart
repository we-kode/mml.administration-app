import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/common/info_title.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Input of a prompt with the switch above it, which selects whether the text
/// is summarized or kept completely.
class PromptFields extends StatelessWidget {
  /// The edited prompt.
  final TextEditingController prompt;

  /// Whether the text is summarized.
  final bool summarize;

  /// Called when the switch changes or null if the prompt is only shown.
  final ValueChanged<bool>? onSummarizeChanged;

  /// Initializes the fields.
  const PromptFields({
    super.key,
    required this.prompt,
    required this.summarize,
    this.onSummarizeChanged,
  });

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WkdSwitchTile(
          contentPadding: EdgeInsets.zero,
          title: InfoTitle(
            title: locales.aiSummarize,
            info: locales.aiSummarizeInfo,
          ),
          value: summarize,
          onChanged: onSummarizeChanged,
        ),
        verticalSpacer,
        TextFormField(
          controller: prompt,
          readOnly: onSummarizeChanged == null,
          minLines: 8,
          maxLines: 20,
          maxLength: 20000,
          decoration: InputDecoration(
            labelText: onSummarizeChanged == null
                ? locales.aiPrompt
                : locales.aiPrompt.required,
            alignLabelWithHint: true,
          ),
          validator: (value) =>
              (value?.trim().isEmpty ?? true) ? locales.aiRequired : null,
        ),
      ],
    );
  }
}

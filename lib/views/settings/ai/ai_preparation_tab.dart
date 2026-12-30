import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/types/ai/ai_reasoning_mode.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';
import 'package:mml_admin/views/settings/ai/ai_api_test.dart';
import 'package:mml_admin/views/settings/ai/ai_endpoint_fields.dart';
import 'package:mml_admin/views/settings/ai/ai_settings_info.dart';

/// Settings of the preparation of transcripts by a language model.
class AiPreparationTab extends StatelessWidget {
  /// View model of the settings.
  final SettingsAiViewModel vm;

  /// Initializes the tab.
  const AiPreparationTab({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var locales = vm.locales;
    var settings = vm.settings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AiEndpointFields(
          vm: vm,
          api: 'chat',
          endpoint: settings.chatEndpoint,
          onEndpoint: (value) => settings.chatEndpoint = value,
          onModel: (value) => settings.chatModel = value,
        ),
        verticalSpacer,
        TextFormField(
          initialValue: settings.contextTokens.toString(),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: locales.aiContextTokens.required,
            helperText: locales.aiContextTokensInfo,
          ),
          validator: vm.validateContext,
          onSaved: (value) => settings.contextTokens =
              int.tryParse(value ?? '') ?? settings.contextTokens,
        ),
        FormSectionTitle(locales.aiReasoning),
        AiSettingsInfo(locales.aiReasoningInfo),
        verticalSpacer,
        SegmentedButton<int>(
          segments: [
            ButtonSegment(
              value: AiReasoningMode.modelDefault,
              label: Text(locales.aiReasoningDefault),
            ),
            ButtonSegment(
              value: AiReasoningMode.effort,
              label: Text(locales.aiReasoningEffort),
            ),
            ButtonSegment(
              value: AiReasoningMode.toggle,
              label: Text(locales.aiReasoningToggle),
            ),
          ],
          selected: {settings.reasoningMode},
          onSelectionChanged: (selection) {
            settings.reasoningMode = selection.first;
            vm.changed();
          },
        ),
        if (settings.reasoningMode == AiReasoningMode.effort) ...[
          verticalSpacer,
          DropdownButtonFormField<String>(
            initialValue:
                settings.reasoningEfforts.contains(settings.reasoningEffort)
                ? settings.reasoningEffort
                : null,
            decoration: InputDecoration(labelText: locales.aiReasoningEffort),
            items: [
              for (var effort in settings.reasoningEfforts)
                DropdownMenuItem(value: effort, child: Text(effort)),
            ],
            onChanged: (value) =>
                settings.reasoningEffort = value ?? settings.reasoningEffort,
          ),
        ],
        if (settings.reasoningMode == AiReasoningMode.toggle)
          WkdSwitchTile(
            contentPadding: EdgeInsets.zero,
            title: Text(locales.aiReasoningEnabled),
            value: settings.reasoningEnabled,
            onChanged: (value) {
              settings.reasoningEnabled = value;
              vm.changed();
            },
          ),
        AiApiTest(vm: vm, api: 'chat'),
      ],
    );
  }
}

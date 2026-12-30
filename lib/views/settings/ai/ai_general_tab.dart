import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';
import 'package:mml_admin/views/settings/ai/ai_endpoint_field.dart';
import 'package:mml_admin/views/settings/ai/ai_key_field.dart';
import 'package:mml_admin/views/settings/ai/ai_settings_info.dart';

/// Settings of all steps of the AI processing and the shared api.
class AiGeneralTab extends StatelessWidget {
  /// View model of the settings.
  final SettingsAiViewModel vm;

  /// Initializes the tab.
  const AiGeneralTab({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var locales = vm.locales;
    var settings = vm.settings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vm.supportsShared) ...[
          FormSectionTitle(locales.aiSharedApi),
          AiSettingsInfo(locales.aiSharedApiInfo),
          verticalSpacer,
          AiEndpointField(
            vm: vm,
            api: SettingsAiViewModel.sharedApi,
            endpoint: settings.sharedEndpoint!,
            onChanged: (value) => settings.sharedEndpoint = value,
          ),
          verticalSpacer,
          AiKeyField(vm: vm, api: SettingsAiViewModel.sharedApi),
          verticalSpacer,
        ],
        WkdSwitchTile(
          contentPadding: EdgeInsets.zero,
          title: Text(locales.aiTitleGeneration),
          subtitle: Text(locales.aiTitleGenerationInfo),
          value: settings.titleGeneration,
          onChanged: (value) {
            settings.titleGeneration = value;
            vm.changed();
          },
        ),
        WkdSwitchTile(
          contentPadding: EdgeInsets.zero,
          title: Text(locales.aiParallelProcessing),
          subtitle: Text(locales.aiParallelProcessingInfo),
          value: settings.parallelProcessing,
          onChanged: (value) {
            settings.parallelProcessing = value;
            vm.changed();
          },
        ),
        WkdSwitchTile(
          contentPadding: EdgeInsets.zero,
          title: Text(locales.aiStagedProcessing),
          subtitle: Text(locales.aiStagedProcessingInfo),
          value: settings.stagedProcessing,
          onChanged: (value) {
            settings.stagedProcessing = value;
            vm.changed();
          },
        ),
      ],
    );
  }
}

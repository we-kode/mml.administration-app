import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';
import 'package:mml_admin/views/settings/ai/ai_api_test.dart';
import 'package:mml_admin/views/settings/ai/ai_endpoint_fields.dart';

/// Settings of the transcription.
class AiTranscriptionTab extends StatelessWidget {
  /// View model of the settings.
  final SettingsAiViewModel vm;

  /// Initializes the tab.
  const AiTranscriptionTab({super.key, required this.vm});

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
          api: 'transcription',
          endpoint: settings.transcriptionEndpoint,
          onEndpoint: (value) => settings.transcriptionEndpoint = value,
          onModel: (value) => settings.transcriptionModel = value,
        ),
        verticalSpacer,
        TextFormField(
          initialValue: settings.transcriptionLanguage ?? '',
          maxLength: 3,
          decoration: InputDecoration(labelText: locales.aiLanguage),
          validator: vm.validateLanguage,
          onSaved: (value) => settings.transcriptionLanguage =
              (value?.trim().isEmpty ?? true) ? null : value!.trim(),
        ),
        AiApiTest(vm: vm, api: 'transcription'),
      ],
    );
  }
}

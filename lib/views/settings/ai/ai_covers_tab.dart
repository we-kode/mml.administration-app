import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';
import 'package:mml_admin/views/settings/ai/ai_api_test.dart';
import 'package:mml_admin/views/settings/ai/ai_endpoint_fields.dart';
import 'package:mml_admin/views/settings/ai/ai_settings_info.dart';

/// Settings of the creation of covers.
class AiCoversTab extends StatelessWidget {
  /// View model of the settings.
  final SettingsAiViewModel vm;

  /// Initializes the tab.
  const AiCoversTab({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var settings = vm.settings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AiSettingsInfo(vm.locales.aiImageInfo),
        verticalSpacer,
        AiEndpointFields(
          vm: vm,
          api: 'image',
          endpoint: settings.imageEndpoint,
          onEndpoint: (value) => settings.imageEndpoint = value,
          onModel: (value) => settings.imageModel = value,
        ),
        AiApiTest(vm: vm, api: 'image'),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';

/// Field of the endpoint of an [api].
class AiEndpointField extends StatelessWidget {
  /// View model of the settings.
  final SettingsAiViewModel vm;

  /// Name of the api.
  final String api;

  /// The endpoint shown first.
  final String endpoint;

  /// Called with the changed endpoint.
  final ValueChanged<String> onChanged;

  /// Initializes the field.
  const AiEndpointField({
    super.key,
    required this.vm,
    required this.api,
    required this.endpoint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: ValueKey('endpoint-$api'),
      initialValue: endpoint,
      keyboardType: TextInputType.url,
      decoration: InputDecoration(
        labelText: vm.locales.aiEndpoint,
        hintText: vm.locales.aiEndpointHint,
        helperText: api != SettingsAiViewModel.sharedApi && vm.supportsShared
            ? vm.locales.aiSharedApiHint
            : null,
      ),
      validator: vm.validateEndpoint,
      onChanged: (value) {
        onChanged(value.trim());
        vm.changed();
      },
      onSaved: (value) => onChanged(value?.trim() ?? ''),
    );
  }
}

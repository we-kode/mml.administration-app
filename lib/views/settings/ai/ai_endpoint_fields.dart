import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/components/forms/suggestion_field.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';
import 'package:mml_admin/views/settings/ai/ai_endpoint_field.dart';
import 'package:mml_admin/views/settings/ai/ai_key_field.dart';

/// Fields of the endpoint, the model and, unless the shared api is used, the
/// key of an [api].
class AiEndpointFields extends StatelessWidget {
  /// View model of the settings.
  final SettingsAiViewModel vm;

  /// Name of the api.
  final String api;

  /// The endpoint shown first.
  final String endpoint;

  /// Called with the changed endpoint.
  final ValueChanged<String> onEndpoint;

  /// Called with the model, when the form is saved.
  final ValueChanged<String> onModel;

  /// Initializes the fields.
  const AiEndpointFields({
    super.key,
    required this.vm,
    required this.api,
    required this.endpoint,
    required this.onEndpoint,
    required this.onModel,
  });

  @override
  Widget build(BuildContext context) {
    var locales = vm.locales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AiEndpointField(
          vm: vm,
          api: api,
          endpoint: endpoint,
          onChanged: onEndpoint,
        ),
        verticalSpacer,
        SuggestionField<String>(
          controller: vm.models[api]!,
          suggest: (text) => vm.suggestModels(api, text),
          labelOf: (model) => model,
          isNamed: (model, text) => model == text,
          onSelected: (model) => vm.models[api]!.text = model,
          suggestOnFocus: true,
          builder: (context, focusNode) => TextFormField(
            controller: vm.models[api],
            focusNode: focusNode,
            decoration: InputDecoration(
              labelText: locales.aiModel,
              helperText: switch (vm.modelErrors[api]) {
                null || '' => null,
                var error => locales.aiModelsFailed(error),
              },
              helperMaxLines: 3,
            ),
            onSaved: (value) => onModel(value?.trim() ?? ''),
          ),
        ),
        if (!vm.usesShared(api)) ...[
          verticalSpacer,
          AiKeyField(vm: vm, api: api),
        ],
      ],
    );
  }
}

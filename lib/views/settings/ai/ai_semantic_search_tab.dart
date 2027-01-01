import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';
import 'package:mml_admin/views/settings/ai/ai_api_test.dart';
import 'package:mml_admin/views/settings/ai/ai_endpoint_fields.dart';

/// Settings of the semantic search.
class AiSemanticSearchTab extends StatelessWidget {
  /// View model of the settings.
  final SettingsAiViewModel vm;

  /// Initializes the tab.
  const AiSemanticSearchTab({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var locales = vm.locales;
    var settings = vm.settings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!settings.vectorStoreAvailable) _vectorStoreMissing(context),
        AiEndpointFields(
          vm: vm,
          api: 'embedding',
          endpoint: settings.embeddingEndpoint,
          onEndpoint: (value) => settings.embeddingEndpoint = value,
          onModel: (value) => settings.embeddingModel = value,
        ),
        verticalSpacer,
        TextFormField(
          initialValue: settings.semanticThreshold.toString(),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: locales.aiSemanticThreshold.required,
          ),
          validator: vm.validateThreshold,
          onSaved: (value) => settings.semanticThreshold =
              double.tryParse((value ?? '').replaceAll(',', '.')) ??
              settings.semanticThreshold,
        ),
        AiApiTest(vm: vm, api: 'embedding'),
      ],
    );
  }

  Widget _vectorStoreMissing(BuildContext context) {
    var status = Theme.of(context).extension<WkdStatusColors>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: WkdSpace.s2),
      child: Container(
        padding: const EdgeInsets.all(WkdSpace.s3),
        decoration: BoxDecoration(
          color: status.warningContainer,
          borderRadius: BorderRadius.circular(WkdShape.medium),
        ),
        child: Row(
          children: [
            Icon(Symbols.warning, color: status.onWarningContainer, fill: 1),
            const SizedBox(width: WkdSpace.s3),
            Expanded(
              child: SelectableText(
                vm.locales.aiVectorStoreMissing,
                style: TextStyle(color: status.onWarningContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/info_title.dart';
import 'package:mml_admin/components/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/wkd_status_colors.dart';
import 'package:mml_admin/types/ai_reasoning_mode.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';
import 'package:provider/provider.dart';

/// Dialog to edit the settings of the AI processing.
class SettingsAiScreen extends StatelessWidget {
  /// Initializes the instance.
  const SettingsAiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SettingsAiViewModel>(
      create: (context) => SettingsAiViewModel(),
      builder: (context, _) {
        var vm = Provider.of<SettingsAiViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return AlertDialog(
          title: Text(locales.aiProcessing),
          content: SizedBox(
            width: 560,
            child: FutureBuilder(
              future: vm.init(context),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [CircularProgressIndicator()],
                  );
                }

                return snapshot.data!
                    ? Form(
                        key: vm.formKey,
                        child: SingleChildScrollView(
                          child: Consumer<SettingsAiViewModel>(
                            builder: (context, vm, _) => _form(context, vm),
                          ),
                        ),
                      )
                    : Container();
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(locales.cancel),
            ),
            FilledButton(
              onPressed: () => vm.save(context),
              child: Text(locales.save),
            ),
          ],
        );
      },
    );
  }

  Widget _form(BuildContext context, SettingsAiViewModel vm) {
    var locales = vm.locales;
    var settings = vm.settings;
    var textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: InfoTitle(
            title: locales.aiEnabled,
            info: locales.aiEnabledInfo,
          ),
          value: settings.enabled,
          onChanged: (value) {
            settings.enabled = value;
            vm.changed();
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: InfoTitle(
            title: locales.aiTitleGeneration,
            info: locales.aiTitleGenerationInfo,
          ),
          value: settings.titleGeneration,
          onChanged: (value) {
            settings.titleGeneration = value;
            vm.changed();
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: InfoTitle(
            title: locales.aiParallelProcessing,
            info: locales.aiParallelProcessingInfo,
          ),
          value: settings.parallelProcessing,
          onChanged: (value) {
            settings.parallelProcessing = value;
            vm.changed();
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: InfoTitle(
            title: locales.aiStagedProcessing,
            info: locales.aiStagedProcessingInfo,
          ),
          value: settings.stagedProcessing,
          onChanged: (value) {
            settings.stagedProcessing = value;
            vm.changed();
          },
        ),
        _section(context, vm, locales.aiTranscription, 'transcription'),
        _endpointFields(
          vm,
          'transcription',
          settings.transcriptionEndpoint,
          (value) => settings.transcriptionEndpoint = value,
          settings.transcriptionModel,
          (value) => settings.transcriptionModel = value,
        ),
        TextFormField(
          initialValue: settings.transcriptionLanguage ?? '',
          maxLength: 3,
          decoration: InputDecoration(labelText: locales.aiLanguage),
          validator: vm.validateLanguage,
          onSaved: (value) => settings.transcriptionLanguage =
              (value?.trim().isEmpty ?? true) ? null : value!.trim(),
        ),
        _section(context, vm, locales.aiPreparation, 'chat'),
        _endpointFields(
          vm,
          'chat',
          settings.chatEndpoint,
          (value) => settings.chatEndpoint = value,
          settings.chatModel,
          (value) => settings.chatModel = value,
        ),
        verticalSpacer,
        TextFormField(
          initialValue: settings.contextTokens.toString(),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: locales.aiContextTokens,
            helperText: locales.aiContextTokensInfo,
            helperMaxLines: 3,
          ),
          validator: vm.validateContext,
          onSaved: (value) => settings.contextTokens =
              int.tryParse(value ?? '') ?? settings.contextTokens,
        ),
        verticalSpacer,
        InfoTitle(
          title: locales.aiReasoning,
          info: locales.aiReasoningInfo,
          style: textTheme.labelLarge,
        ),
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
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(locales.aiReasoningEnabled),
            value: settings.reasoningEnabled,
            onChanged: (value) {
              settings.reasoningEnabled = value;
              vm.changed();
            },
          ),
        _section(context, vm, locales.aiSemanticSearch, 'embedding'),
        if (!settings.vectorStoreAvailable) _vectorStoreMissing(context, vm),
        _endpointFields(
          vm,
          'embedding',
          settings.embeddingEndpoint,
          (value) => settings.embeddingEndpoint = value,
          settings.embeddingModel,
          (value) => settings.embeddingModel = value,
        ),
        verticalSpacer,
        TextFormField(
          initialValue: settings.semanticThreshold.toString(),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: locales.aiSemanticThreshold),
          validator: vm.validateThreshold,
          onSaved: (value) => settings.semanticThreshold =
              double.tryParse((value ?? '').replaceAll(',', '.')) ??
              settings.semanticThreshold,
        ),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    SettingsAiViewModel vm,
    String title,
    String api,
  ) {
    var testing = vm.testing.contains(api);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Tooltip(
                message: vm.locales.aiTestInfo,
                child: OutlinedButton.icon(
                  onPressed: testing ? null : () => vm.test(api),
                  icon: testing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Symbols.network_check),
                  label: Text(vm.locales.aiTest),
                ),
              ),
            ],
          ),
          if (vm.results[api] case var result?) ...[
            verticalSpacer,
            _testResult(context, vm.locales, result),
          ],
        ],
      ),
    );
  }

  Widget _testResult(
    BuildContext context,
    AppLocalizations locales,
    ({bool success, String message, int? statusCode}) result,
  ) {
    var colors = Theme.of(context).colorScheme;
    var status = Theme.of(context).extension<WkdStatusColors>()!;
    var (icon, background, foreground, text) = result.success
        ? (
            Symbols.check_circle,
            status.successContainer,
            status.onSuccessContainer,
            locales.aiTestSuccess,
          )
        : result.statusCode == 429
        ? (
            Symbols.warning,
            status.warningContainer,
            status.onWarningContainer,
            locales.aiTestRateLimited(result.message),
          )
        : (
            Symbols.error,
            colors.errorContainer,
            colors.onErrorContainer,
            locales.aiTestFailed(result.message),
          );
    return _banner(icon, background, foreground, text);
  }

  Widget _banner(
    IconData icon,
    Color background,
    Color foreground,
    String text,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: foreground, fill: 1),
          const SizedBox(width: 12),
          Expanded(
            child: SelectableText(text, style: TextStyle(color: foreground)),
          ),
        ],
      ),
    );
  }

  Widget _endpointFields(
    SettingsAiViewModel vm,
    String api,
    String endpoint,
    void Function(String) saveEndpoint,
    String model,
    void Function(String) saveModel,
  ) {
    var locales = vm.locales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          initialValue: endpoint,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: locales.aiEndpoint,
            hintText: locales.aiEndpointHint,
          ),
          validator: vm.validateEndpoint,
          onSaved: (value) => saveEndpoint(value?.trim() ?? ''),
        ),
        verticalSpacer,
        TextFormField(
          initialValue: model,
          decoration: InputDecoration(labelText: locales.aiModel),
          onSaved: (value) => saveModel(value?.trim() ?? ''),
        ),
        verticalSpacer,
        TextFormField(
          controller: vm.keys[api],
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: locales.aiApiKey,
            helperText: vm.hasKey(api) ? locales.aiApiKeyStored : null,
            suffixIcon: vm.hasKey(api)
                ? IconButton(
                    tooltip: locales.aiRemoveKey,
                    icon: const Icon(Symbols.key_off),
                    onPressed: () => vm.removeKey(api),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _vectorStoreMissing(BuildContext context, SettingsAiViewModel vm) {
    var status = Theme.of(context).extension<WkdStatusColors>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _banner(
        Symbols.warning,
        status.warningContainer,
        status.onWarningContainer,
        vm.locales.aiVectorStoreMissing,
      ),
    );
  }
}

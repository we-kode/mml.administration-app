import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/extensions/common/required_label.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/forms/wkd_password_field.dart';
import 'package:mml_admin/components/forms/suggestion_field.dart';
import 'package:mml_admin/components/forms/connection_test.dart';
import 'package:mml_admin/components/common/inline_status.dart';
import 'package:mml_admin/types/common/inline_status_kind.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:mml_admin/types/ai/ai_reasoning_mode.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Form, shown in a side sheet, to edit the settings of the AI processing.
class SettingsAiScreen extends StatelessWidget {
  /// The service to use instead of the default one.
  final AiService? service;

  /// Initializes the instance.
  const SettingsAiScreen({super.key, this.service});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SettingsAiViewModel>(
      create: (context) => SettingsAiViewModel(service: service),
      builder: (context, _) {
        var vm = Provider.of<SettingsAiViewModel>(context, listen: false);
        var locales = AppLocalizations.of(context)!;

        return AsyncContent<bool>(
          load: () => vm.init(context),
          frame: (context, state) => FormPane(
            title: locales.aiProcessing,
            onClose: () => Navigator.pop(context),
            child: state,
          ),
          builder: (context, loaded) {
            if (!loaded) {
              return FormPane(
                title: locales.aiProcessing,
                onClose: () => Navigator.pop(context),
                child: const SizedBox.shrink(),
              );
            }

            Widget tab(Widget Function(SettingsAiViewModel vm) content) =>
                Consumer<SettingsAiViewModel>(
                  builder: (context, vm, _) => content(vm),
                );
            return Form(
              key: vm.formKey,
              child: FormPane(
                title: locales.aiProcessing,
                onClose: () => Navigator.pop(context),
                onSave: () => vm.save(context),
                tabs: [
                  (
                    Tab(text: locales.general),
                    tab((vm) => _general(context, vm)),
                  ),
                  (
                    Tab(text: locales.aiTranscription),
                    tab((vm) => _transcription(context, vm)),
                  ),
                  (
                    Tab(text: locales.aiPreparation),
                    tab((vm) => _preparation(context, vm)),
                  ),
                  (
                    Tab(text: locales.aiSemanticSearch),
                    tab((vm) => _semanticSearch(context, vm)),
                  ),
                  (
                    Tab(text: locales.covers),
                    tab((vm) => _covers(context, vm)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _general(BuildContext context, SettingsAiViewModel vm) {
    var locales = vm.locales;
    var settings = vm.settings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vm.supportsShared) ...[
          FormSectionTitle(locales.aiSharedApi),
          _info(context, locales.aiSharedApiInfo),
          verticalSpacer,
          _endpointField(
            vm,
            SettingsAiViewModel.sharedApi,
            settings.sharedEndpoint!,
            (value) => settings.sharedEndpoint = value,
          ),
          verticalSpacer,
          _keyField(vm, SettingsAiViewModel.sharedApi),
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

  Widget _transcription(BuildContext context, SettingsAiViewModel vm) {
    var locales = vm.locales;
    var settings = vm.settings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _endpointFields(
          vm,
          'transcription',
          settings.transcriptionEndpoint,
          (value) => settings.transcriptionEndpoint = value,
          (value) => settings.transcriptionModel = value,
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
        _test(context, vm, 'transcription'),
      ],
    );
  }

  Widget _preparation(BuildContext context, SettingsAiViewModel vm) {
    var locales = vm.locales;
    var settings = vm.settings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _endpointFields(
          vm,
          'chat',
          settings.chatEndpoint,
          (value) => settings.chatEndpoint = value,
          (value) => settings.chatModel = value,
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
        _info(context, locales.aiReasoningInfo),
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
        _test(context, vm, 'chat'),
      ],
    );
  }

  Widget _semanticSearch(BuildContext context, SettingsAiViewModel vm) {
    var locales = vm.locales;
    var settings = vm.settings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!settings.vectorStoreAvailable) _vectorStoreMissing(context, vm),
        _endpointFields(
          vm,
          'embedding',
          settings.embeddingEndpoint,
          (value) => settings.embeddingEndpoint = value,
          (value) => settings.embeddingModel = value,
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
        _test(context, vm, 'embedding'),
      ],
    );
  }

  Widget _covers(BuildContext context, SettingsAiViewModel vm) {
    var settings = vm.settings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _info(context, vm.locales.aiImageInfo),
        verticalSpacer,
        _endpointFields(
          vm,
          'image',
          settings.imageEndpoint,
          (value) => settings.imageEndpoint = value,
          (value) => settings.imageModel = value,
        ),
        _test(context, vm, 'image'),
      ],
    );
  }

  Widget _test(BuildContext context, SettingsAiViewModel vm, String api) {
    return Padding(
      padding: const EdgeInsets.only(top: WkdSpace.s2),
      child: ConnectionTest(
        label: vm.locales.aiTest,
        tooltip: vm.locales.aiTestInfo,
        testing: vm.testing.contains(api),
        onTest: () => vm.test(api),
        result: switch (vm.results[api]) {
          var result? => _testResult(context, vm.locales, result),
          null => null,
        },
      ),
    );
  }

  Widget _testResult(
    BuildContext context,
    AppLocalizations locales,
    ({bool success, String message, int? statusCode}) result,
  ) {
    return result.success
        ? InlineStatus(
            text: locales.aiTestSuccess,
            kind: InlineStatusKind.success,
          )
        : result.statusCode == 429
        ? InlineStatus(
            text: locales.aiTestRateLimited(result.message),
            kind: InlineStatusKind.warning,
          )
        : InlineStatus(
            text: locales.aiTestFailed(result.message),
            kind: InlineStatusKind.error,
          );
  }

  Widget _banner(
    IconData icon,
    Color background,
    Color foreground,
    String text,
  ) {
    return Container(
      padding: const EdgeInsets.all(WkdSpace.s3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(WkdShape.medium),
      ),
      child: Row(
        children: [
          Icon(icon, color: foreground, fill: 1),
          const SizedBox(width: WkdSpace.s3),
          Expanded(
            child: SelectableText(text, style: TextStyle(color: foreground)),
          ),
        ],
      ),
    );
  }

  Widget _info(BuildContext context, String text) {
    var theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _endpointFields(
    SettingsAiViewModel vm,
    String api,
    String endpoint,
    void Function(String) saveEndpoint,
    void Function(String) saveModel,
  ) {
    var locales = vm.locales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _endpointField(vm, api, endpoint, saveEndpoint),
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
            onSaved: (value) => saveModel(value?.trim() ?? ''),
          ),
        ),
        if (!vm.usesShared(api)) ...[verticalSpacer, _keyField(vm, api)],
      ],
    );
  }

  Widget _endpointField(
    SettingsAiViewModel vm,
    String api,
    String endpoint,
    void Function(String) save,
  ) {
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
        save(value.trim());
        vm.changed();
      },
      onSaved: (value) => save(value?.trim() ?? ''),
    );
  }

  Widget _keyField(SettingsAiViewModel vm, String api) {
    var locales = vm.locales;
    var isStored = vm.hasKey(api);
    return ValueListenableBuilder(
      valueListenable: vm.keys[api]!,
      builder: (context, entered, _) => WkdPasswordField(
        key: ValueKey('key-$api'),
        controller: vm.keys[api],
        // The server never returns a stored key.
        showsToggle: !isStored || entered.text.isNotEmpty,
        decoration: InputDecoration(
          labelText: locales.aiApiKey,
          helperText: isStored ? locales.aiApiKeyStored : null,
        ),
        actions: [
          if (isStored)
            IconButton(
              tooltip: locales.aiRemoveKey,
              icon: const Icon(Symbols.key_off),
              onPressed: () => vm.removeKey(api),
            ),
        ],
      ),
    );
  }

  Widget _vectorStoreMissing(BuildContext context, SettingsAiViewModel vm) {
    var status = Theme.of(context).extension<WkdStatusColors>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: WkdSpace.s2),
      child: _banner(
        Symbols.warning,
        status.warningContainer,
        status.onWarningContainer,
        vm.locales.aiVectorStoreMissing,
      ),
    );
  }
}

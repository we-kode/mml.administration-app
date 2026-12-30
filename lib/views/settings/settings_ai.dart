import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';
import 'package:mml_admin/views/settings/ai/ai_covers_tab.dart';
import 'package:mml_admin/views/settings/ai/ai_general_tab.dart';
import 'package:mml_admin/views/settings/ai/ai_preparation_tab.dart';
import 'package:mml_admin/views/settings/ai/ai_semantic_search_tab.dart';
import 'package:mml_admin/views/settings/ai/ai_transcription_tab.dart';
import 'package:provider/provider.dart';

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
                    tab((vm) => AiGeneralTab(vm: vm)),
                  ),
                  (
                    Tab(text: locales.aiTranscription),
                    tab((vm) => AiTranscriptionTab(vm: vm)),
                  ),
                  (
                    Tab(text: locales.aiPreparation),
                    tab((vm) => AiPreparationTab(vm: vm)),
                  ),
                  (
                    Tab(text: locales.aiSemanticSearch),
                    tab((vm) => AiSemanticSearchTab(vm: vm)),
                  ),
                  (Tab(text: locales.covers), tab((vm) => AiCoversTab(vm: vm))),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_status.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/view_models/settings/settings_forms.dart';
import 'package:mml_admin/views/settings/categories/settings_entry.dart';
import 'package:mml_admin/views/settings/settings_ai.dart';
import 'package:provider/provider.dart';

/// Switches the AI features and opens their settings.
class SettingsAi extends StatelessWidget {
  /// View model of the settings.
  final SettingsViewModel vm;

  /// State of the AI features.
  final AiStatus status;

  /// Initializes the settings.
  const SettingsAi({super.key, required this.vm, required this.status});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WkdSwitchTile(
          secondary: const Icon(Symbols.auto_awesome),
          title: Text(locales.aiEnabled),
          subtitle: Text(locales.aiEnabledInfo),
          value: status.enabled,
          onChanged: (value) async {
            if (await Provider.of<SettingsForms>(
              context,
              listen: false,
            ).leave(context)) {
              await vm.updateAiEnabled(value);
            }
          },
        ),
        SettingsEntry(
          icon: Symbols.tune,
          title: locales.aiProcessing,
          info: locales.aiProcessingInfo,
          form: const SettingsAiScreen(),
          enabled: status.enabled,
        ),
      ],
    );
  }
}

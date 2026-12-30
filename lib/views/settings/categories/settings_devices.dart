import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/warning_banner.dart';
import 'package:mml_admin/components/forms/section_dropdown.dart';
import 'package:mml_admin/types/clients/client_confirmation.dart';
import 'package:mml_admin/view_models/settings/settings.dart';

/// Settings of the registration of devices.
class SettingsDevices extends StatelessWidget {
  /// View model of the settings.
  final SettingsViewModel vm;

  /// How the code of a new device is confirmed.
  final ClientConfirmation confirmation;

  /// Initializes the settings.
  const SettingsDevices({
    super.key,
    required this.vm,
    required this.confirmation,
  });

  @override
  Widget build(BuildContext context) {
    final locales = vm.locales;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: const Icon(Symbols.pin),
          title: Text(locales.confirmationCode),
          subtitle: Text(switch (confirmation) {
            ClientConfirmation.off => locales.confirmationOffInfo,
            ClientConfirmation.compare => locales.confirmationCompareInfo,
            ClientConfirmation.enter => locales.confirmationEnterInfo,
          }),
          trailing: SectionDropdown<ClientConfirmation>(
            values: ClientConfirmation.values,
            selected: confirmation,
            label: (value) => switch (value) {
              ClientConfirmation.off => locales.confirmationOff,
              ClientConfirmation.compare => locales.confirmationCompare,
              ClientConfirmation.enter => locales.confirmationEnter,
            },
            onSelected: vm.updateConfirmation,
          ),
        ),
        if (confirmation != ClientConfirmation.off)
          WarningBanner(text: locales.confirmationOldApps, isProblem: false),
      ],
    );
  }
}

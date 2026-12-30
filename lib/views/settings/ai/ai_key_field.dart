import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/wkd_password_field.dart';
import 'package:mml_admin/view_models/settings/settings_ai.dart';

/// Field of the key of an [api]. A stored key is never shown, but can be
/// replaced or removed.
class AiKeyField extends StatelessWidget {
  /// View model of the settings.
  final SettingsAiViewModel vm;

  /// Name of the api.
  final String api;

  /// Initializes the field.
  const AiKeyField({super.key, required this.vm, required this.api});

  @override
  Widget build(BuildContext context) {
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
}

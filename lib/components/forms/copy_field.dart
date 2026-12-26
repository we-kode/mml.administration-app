import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Read-only field showing a [value], which the admin copies to another
/// program, e.g. an address or a code, with a button copying it and a
/// message, that it was copied.
class CopyField extends StatelessWidget {
  /// Label of the field.
  final String label;

  /// The shown and copied value.
  final String value;

  /// Whether the value is shown in a monospace font, e.g. a code.
  final bool monospace;

  /// Initializes the field.
  const CopyField({
    super.key,
    required this.label,
    required this.value,
    this.monospace = false,
  });

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return TextFormField(
      key: ValueKey('$label$value'),
      initialValue: value,
      readOnly: true,
      style: monospace ? const TextStyle(fontFamily: 'monospace') : null,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          icon: const Icon(Symbols.content_copy),
          tooltip: locales.copy,
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await Clipboard.setData(ClipboardData(text: value));
            messenger.showSnackBar(SnackBar(content: Text(locales.copied)));
          },
        ),
      ),
    );
  }
}

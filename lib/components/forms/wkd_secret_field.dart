import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/wkd_password_field.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// A form field for a credential, which the server stores without returning
/// it. A [stored] value is shown masked with buttons to replace or remove it.
/// Replacing shows an empty field; cancelling keeps the stored value.
class WkdSecretField extends StatefulWidget {
  /// Initializes the [WkdSecretField].
  const WkdSecretField({
    super.key,
    required this.decoration,
    required this.onChanged,
    this.stored = false,
    this.obscure = true,
    this.enabled,
    this.onRemove,
    this.removeLabel,
  });

  /// Decoration of the field.
  final InputDecoration decoration;

  /// Called with the entered value; an empty value keeps the stored one.
  final ValueChanged<String> onChanged;

  /// Whether the server stores a value for the field.
  final bool stored;

  /// Whether the entered value is hidden until the admin shows it.
  final bool obscure;

  /// Whether the field accepts input.
  final bool? enabled;

  /// Removes the stored value. Null hides the remove button.
  final VoidCallback? onRemove;

  /// Tooltip of the remove button.
  final String? removeLabel;

  @override
  State<WkdSecretField> createState() => _WkdSecretFieldState();
}

class _WkdSecretFieldState extends State<WkdSecretField> {
  final TextEditingController _controller = TextEditingController();
  bool _replacing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _cancel() {
    _controller.clear();
    widget.onChanged('');
    setState(() => _replacing = false);
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final enabled = widget.enabled ?? true;

    if (widget.stored && !_replacing) {
      return TextFormField(
        key: const ValueKey('stored'),
        initialValue: '••••••••',
        readOnly: true,
        enabled: widget.enabled,
        decoration: widget.decoration.copyWith(
          helperText: widget.decoration.helperText ?? locales.secretStored,
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: locales.edit,
                icon: const Icon(Symbols.edit),
                onPressed: enabled
                    ? () => setState(() => _replacing = true)
                    : null,
              ),
              if (widget.onRemove != null)
                IconButton(
                  tooltip: widget.removeLabel,
                  icon: const Icon(Symbols.key_off),
                  color: Theme.of(context).colorScheme.error,
                  onPressed: enabled ? widget.onRemove : null,
                ),
            ],
          ),
        ),
      );
    }

    final cancel = widget.stored
        ? [
            IconButton(
              tooltip: locales.cancel,
              icon: const Icon(Symbols.close),
              onPressed: _cancel,
            ),
          ]
        : <Widget>[];

    if (widget.obscure) {
      return WkdPasswordField(
        key: const ValueKey('entry'),
        controller: _controller,
        enabled: widget.enabled,
        decoration: widget.decoration,
        onChanged: widget.onChanged,
        actions: cancel,
      );
    }

    return TextFormField(
      key: const ValueKey('entry'),
      controller: _controller,
      enabled: widget.enabled,
      autocorrect: false,
      decoration: widget.decoration.copyWith(
        suffixIcon: cancel.isEmpty
            ? null
            : Row(mainAxisSize: MainAxisSize.min, children: cancel),
      ),
      onChanged: widget.onChanged,
    );
  }
}

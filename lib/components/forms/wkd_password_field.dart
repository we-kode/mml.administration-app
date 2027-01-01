import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// A password form field whose text can be shown and hidden with a toggle
/// button inside the field.
class WkdPasswordField extends StatefulWidget {
  /// Initializes the [WkdPasswordField].
  const WkdPasswordField({
    super.key,
    this.decoration = const InputDecoration(),
    this.enabled,
    this.autofillHints,
    this.autovalidateMode,
    this.validator,
    this.onChanged,
    this.onSaved,
    this.onFieldSubmitted,
    this.controller,
    this.actions = const [],
    this.showsToggle = true,
  });

  /// Decoration of the field; the visibility toggle replaces its suffix icon.
  final InputDecoration decoration;

  /// Whether the field accepts input.
  final bool? enabled;

  /// Autofill hints of the field.
  final Iterable<String>? autofillHints;

  /// When the [validator] runs.
  final AutovalidateMode? autovalidateMode;

  /// Validates the entered password.
  final FormFieldValidator<String>? validator;

  /// Called when the entered password changes.
  final ValueChanged<String>? onChanged;

  /// Called when the surrounding form is saved.
  final FormFieldSetter<String>? onSaved;

  /// Called when the user submits the field.
  final ValueChanged<String>? onFieldSubmitted;

  /// Controls the entered password.
  final TextEditingController? controller;

  /// Further buttons shown before the visibility toggle.
  final List<Widget> actions;

  /// Whether the visibility toggle is shown, e.g. not without a text to show.
  final bool showsToggle;

  @override
  State<WkdPasswordField> createState() => _WkdPasswordFieldState();
}

class _WkdPasswordFieldState extends State<WkdPasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: !_visible,
      enableSuggestions: false,
      autocorrect: false,
      keyboardType: TextInputType.visiblePassword,
      autofillHints: widget.autofillHints,
      autovalidateMode: widget.autovalidateMode,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onSaved: widget.onSaved,
      onFieldSubmitted: widget.onFieldSubmitted,
      decoration: widget.decoration.copyWith(
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...widget.actions,
            if (widget.showsToggle)
              IconButton(
                tooltip: _visible ? locales.hidePassword : locales.showPassword,
                icon: Icon(
                  _visible ? Symbols.visibility_off : Symbols.visibility,
                ),
                onPressed: () => setState(() => _visible = !_visible),
              ),
          ],
        ),
      ),
    );
  }
}

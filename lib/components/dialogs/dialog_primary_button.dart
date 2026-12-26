import 'package:material_ui/material_ui.dart';

/// Confirming action of a dialog: a filled button, which has the focus when
/// the dialog opens, so Enter runs it.
class DialogPrimaryButton extends StatelessWidget {
  /// Label of the action.
  final String label;

  /// Runs the action. Null disables the button.
  final VoidCallback? onPressed;

  /// Whether the action deletes or discards data, which colors it as error.
  final bool destructive;

  /// Whether the button takes the focus. Dialogs with a text field keep the
  /// focus in the field, which submits with Enter itself.
  final bool autofocus;

  /// Initializes the button.
  const DialogPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.destructive = false,
    this.autofocus = true,
  });

  @override
  Widget build(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    return FilledButton(
      autofocus: autofocus,
      onPressed: onPressed,
      style: destructive
          ? FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            )
          : null,
      child: Text(label),
    );
  }
}

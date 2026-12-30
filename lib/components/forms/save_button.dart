import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Button, which saves a form, with the progress in its place while it is saved.
class SaveButton extends StatelessWidget {
  /// Name of the action.
  final String label;

  /// Whether the form is being saved.
  final bool saving;

  /// Saves the form. Null disables the button.
  final VoidCallback? onPressed;

  /// Initializes the widget.
  const SaveButton({
    super.key,
    required this.label,
    required this.saving,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    var text = Text(label);
    return FilledButton(
      onPressed: onPressed,
      // The label keeps the width of the button.
      child: saving
          ? Stack(
              alignment: Alignment.center,
              children: [
                Opacity(opacity: 0, child: text),
                const SizedBox.square(
                  dimension: WkdSpace.s4,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            )
          : text,
    );
  }
}

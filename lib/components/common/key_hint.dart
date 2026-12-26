import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Small bordered label of a keyboard shortcut, like "Strg F".
class KeyHint extends StatelessWidget {
  /// The keys of the shortcut.
  final String keys;

  /// Initializes the label.
  const KeyHint(this.keys, {super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s1),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(WkdShape.extraSmall),
      ),
      child: Text(
        keys,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

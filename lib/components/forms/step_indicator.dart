import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_breakpoint.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Steps of a wizard in one line, each with a dot: done steps are checked,
/// the [current] step is marked. In narrow windows only the current step
/// shows its name, so the line never wraps.
class StepIndicator extends StatelessWidget {
  /// Names of the steps.
  final List<String> steps;

  /// Index of the current step. An index after the last step marks all
  /// steps as done.
  final int current;

  /// Initializes the indicator.
  const StepIndicator({super.key, required this.steps, required this.current});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var narrow = MediaQuery.sizeOf(context).width < WkdBreakpoint.medium;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s6,
        0,
        WkdSpace.s6,
        WkdSpace.s2,
      ),
      child: Row(
        spacing: WkdSpace.s4,
        children: [
          for (var (i, step) in steps.indexed)
            _step(theme, i, narrow && i != current ? null : step),
        ],
      ),
    );
  }

  /// Returns the dot of the step at [index] followed by its [name], if set.
  Widget _step(ThemeData theme, int index, String? name) {
    var icon = Icon(
      index < current
          ? Symbols.check_circle
          : index == current
          ? Symbols.radio_button_checked
          : Symbols.radio_button_unchecked,
      size: WkdSize.iconSmall,
      fill: index <= current ? 1 : 0,
      color: index <= current
          ? theme.colorScheme.primary
          : theme.colorScheme.onSurfaceVariant,
    );
    if (name == null) {
      return icon;
    }

    return Flexible(
      // longer names get more of the line, the icon counts as 4 letters
      flex: name.length + 4,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: WkdSpace.s1,
        children: [
          icon,
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: index == current
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

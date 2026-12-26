import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Dropdown menu next to a setting or in the controls of a statistics
/// section, which shows the [values] with their [label] and reports the
/// selected value at once.
class SectionDropdown<T> extends StatelessWidget {
  /// The selectable values.
  final Iterable<T> values;

  /// The selected value.
  final T selected;

  /// Returns the label of a value.
  final String Function(T value) label;

  /// Returns the icon of a value, if the values have icons.
  final Widget Function(T value)? icon;

  /// Called with the newly selected value.
  final void Function(T value) onSelected;

  /// Width of the menu.
  final double width;

  /// Whether the value can be changed.
  final bool enabled;

  /// Initializes the menu.
  const SectionDropdown({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.icon,
    this.width = WkdSize.dropdown,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<T>(
      key: ValueKey(Localizations.localeOf(context)),
      inputDecorationTheme: Theme.of(
        context,
      ).dropdownMenuTheme.inputDecorationTheme,
      width: width,
      enabled: enabled,
      selectOnly: true,
      leadingIcon: icon?.call(selected),
      initialSelection: selected,
      dropdownMenuEntries: [
        for (var value in values)
          DropdownMenuEntry(
            value: value,
            label: label(value),
            leadingIcon: icon?.call(value),
          ),
      ],
      onSelected: (value) {
        if (value != null) {
          onSelected(value);
        }
      },
    );
  }
}

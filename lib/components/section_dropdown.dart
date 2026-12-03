import 'package:material_ui/material_ui.dart';

/// Dropdown menu in the controls of a statistics section, which shows the
/// [values] with their [label] and reports the selected value.
class SectionDropdown<T> extends StatelessWidget {
  /// The selectable values.
  final List<T> values;

  /// The selected value.
  final T selected;

  /// Returns the label of a value.
  final String Function(T value) label;

  /// Called with the newly selected value.
  final void Function(T value) onSelected;

  /// Width of the menu.
  final double width;

  /// Initializes the menu.
  const SectionDropdown({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.width = 240,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<T>(
      width: width,
      initialSelection: selected,
      requestFocusOnTap: false,
      dropdownMenuEntries: [
        for (var value in values)
          DropdownMenuEntry(value: value, label: label(value)),
      ],
      onSelected: (value) {
        if (value != null) {
          onSelected(value);
        }
      },
    );
  }
}

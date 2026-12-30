import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Decorated field with [chips] and an input behind them.
class ChipInput extends StatelessWidget {
  /// Controller of the input.
  final TextEditingController controller;

  /// Focus of the input.
  final FocusNode focusNode;

  /// Label of the field.
  final String label;

  /// Help below the field.
  final String? helper;

  /// Error below the field.
  final String? error;

  /// Button at the end of the field.
  final Widget? suffix;

  /// Whether the field can be changed.
  final bool enabled;

  /// Chips of the chosen values.
  final List<Widget> chips;

  /// Called when enter is pressed. The input keeps the focus.
  final VoidCallback onSubmitted;

  /// Initializes the field.
  const ChipInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.chips,
    required this.onSubmitted,
    this.helper,
    this.error,
    this.suffix,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([focusNode, controller]),
      builder: (context, _) => GestureDetector(
        onTap: enabled ? focusNode.requestFocus : null,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            helperText: helper,
            errorText: error,
            enabled: enabled,
            suffixIcon: suffix,
          ),
          isFocused: focusNode.hasFocus,
          isEmpty: chips.isEmpty && controller.text.isEmpty,
          child: Wrap(
            spacing: WkdSpace.s2,
            runSpacing: WkdSpace.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [...chips, if (enabled) _input()],
          ),
        ),
      ),
    );
  }

  // The input is as wide as its text, so it only moves to the next line if
  // there is no space left next to the chips.
  Widget _input() => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: _inputWidth),
    child: IntrinsicWidth(
      child: Semantics(
        label: label,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          // The theme adds borders to every state, which are not set here.
          decoration: const InputDecoration(
            isCollapsed: true,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
          onEditingComplete: onSubmitted,
        ),
      ),
    ),
  );
}

/// Smallest width of the input next to the chips (2rem).
const double _inputWidth = WkdSpace.s4 * 2;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Input of a code with one box for each digit.
class CodeInput extends StatefulWidget {
  /// Number of digits.
  final int length;

  /// Description of the input for screen readers.
  final String label;

  /// Whether the last code was wrong.
  final bool hasError;

  /// Keeps the entered digits.
  final TextEditingController controller;

  /// Called, when a digit was entered or deleted.
  final ValueChanged<String> onChanged;

  /// Initializes the input.
  const CodeInput({
    super.key,
    required this.length,
    required this.label,
    required this.hasError,
    required this.controller,
    required this.onChanged,
  });

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ExcludeSemantics(
        child: ListenableBuilder(
          listenable: Listenable.merge([widget.controller, _focus]),
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            spacing: WkdSpace.s2,
            children: [for (var i = 0; i < widget.length; i++) _box(i)],
          ),
        ),
      ),
      // One field for all digits: soft keyboards do not report the deletion
      // in an empty field, so separate fields could not go back.
      Positioned.fill(
        child: Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            autofocus: true,
            expands: true,
            maxLines: null,
            showCursor: false,
            enableInteractiveSelection: false,
            style: const TextStyle(color: Colors.transparent),
            decoration: null,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(widget.length),
            ],
            onChanged: widget.onChanged,
          ),
        ),
      ),
    ],
  );

  Widget _box(int index) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final code = widget.controller.text;
    final isActive = _focus.hasFocus && index == code.length;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(WkdShape.extraSmall),
        border: Border.all(
          color: widget.hasError
              ? colors.error
              : isActive
              ? colors.primary
              : colors.outline,
          width: isActive ? 2 : 1,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: WkdSpace.s12,
          minHeight: WkdSpace.s16,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            index < code.length ? code[index] : '',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

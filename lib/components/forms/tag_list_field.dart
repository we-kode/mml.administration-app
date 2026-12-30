import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/suggestion_field.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Field of several tags, e.g. genres, shown as chips. It suggests the known
/// values and takes any other text without comma.
class TagListField extends StatefulWidget {
  /// Label of the field.
  final String label;

  /// Help below the field.
  final String? helper;

  /// The values shown first.
  final List<String> values;

  /// Loads the known values containing the text.
  final Future<ModelList> Function(String text) load;

  /// Called with the changed values.
  final ValueChanged<List<String>> onChanged;

  /// Called when enter is pressed without a typed text.
  final VoidCallback? onSubmitted;

  /// Initializes the field.
  const TagListField({
    super.key,
    required this.label,
    required this.values,
    required this.load,
    required this.onChanged,
    this.helper,
    this.onSubmitted,
  });

  @override
  State<TagListField> createState() => _TagListFieldState();
}

class _TagListFieldState extends State<TagListField> {
  final TextEditingController _controller = TextEditingController();
  late final List<String> _values = List.of(widget.values);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _contains(String value) =>
      _values.any((other) => other.toLowerCase() == value.toLowerCase());

  /// Names with a comma cannot be stored in the list.
  Future<List<String>> _suggest(String text) async => [
    for (var item in (await widget.load(text)).whereType<ModelBase>())
      if (item.getDisplayDescription() case var value
          when value.isNotEmpty && !value.contains(',') && !_contains(value))
        value,
  ];

  /// Adds the values of the [text], which are separated by commas.
  void _add(String text) {
    _controller.clear();
    var added = [
      for (var value in text.split(','))
        if (value.trim().isNotEmpty && !_contains(value.trim())) value.trim(),
    ];
    if (added.isNotEmpty) {
      _change(() => _values.addAll(added));
    }
  }

  void _change(VoidCallback change) {
    setState(change);
    widget.onChanged(_values);
    // The form does not see the text of the chips.
    FormPane.markChanged(context);
  }

  void _submit() {
    if (_controller.text.trim().isEmpty) {
      widget.onSubmitted?.call();
    } else {
      _add(_controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SuggestionField<String>(
      controller: _controller,
      suggest: _suggest,
      labelOf: (value) => value,
      isNamed: (value, text) => value.toLowerCase() == text.toLowerCase(),
      onSelected: _add,
      onLeft: () => _add(_controller.text),
      delay: _delay,
      builder: (context, focusNode) => ListenableBuilder(
        listenable: Listenable.merge([focusNode, _controller]),
        builder: (context, _) => GestureDetector(
          onTap: focusNode.requestFocus,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: widget.label,
              helperText: widget.helper,
            ),
            isFocused: focusNode.hasFocus,
            isEmpty: _values.isEmpty && _controller.text.isEmpty,
            child: Wrap(
              spacing: WkdSpace.s2,
              runSpacing: WkdSpace.s2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var value in _values) _createChip(value),
                _createInput(focusNode),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _createChip(String value) => InputChip(
    label: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
    tooltip: value,
    visualDensity: VisualDensity.compact,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    onDeleted: () => _change(() => _values.remove(value)),
  );

  Widget _createInput(FocusNode focusNode) => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: _inputWidth),
    child: IntrinsicWidth(
      child: Semantics(
        label: widget.label,
        child: TextField(
          controller: _controller,
          focusNode: focusNode,
          // The theme adds borders to every state, which are not set here.
          decoration: const InputDecoration(
            isCollapsed: true,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
          // Keeps the focus to add further values.
          onEditingComplete: _submit,
        ),
      ),
    ),
  );
}

/// Smallest width of the input next to the chips (2rem).
const double _inputWidth = WkdSpace.s4 * 2;

/// Time without typing, after which the server is asked.
const Duration _delay = Duration(milliseconds: 250);

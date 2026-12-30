import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/chip_input.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/suggestion_field.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';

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
      builder: (context, focusNode) => ChipInput(
        controller: _controller,
        focusNode: focusNode,
        label: widget.label,
        helper: widget.helper,
        chips: [for (var value in _values) _createChip(value)],
        onSubmitted: _submit,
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
}

/// Time without typing, after which the server is asked.
const Duration _delay = Duration(milliseconds: 250);

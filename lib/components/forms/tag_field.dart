import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/suggestion_field.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';

/// Field of a tag, e.g. the artist, which suggests the known values and takes
/// any other text.
class TagField extends StatefulWidget {
  /// Label of the field.
  final String label;

  /// The value shown first.
  final String? value;

  /// Loads the known values containing the text.
  final Future<ModelList> Function(String text) load;

  /// Whether the value can be changed.
  final bool enabled;

  /// Called with the typed or chosen value.
  final ValueChanged<String> onChanged;

  /// Returns the error of the text, which is also shown for the first value,
  /// or null, if it is valid.
  final FormFieldValidator<String>? validator;

  /// Button at the end of the field.
  final Widget? suffix;

  /// Called when enter is pressed without choosing a suggestion.
  final VoidCallback? onSubmitted;

  /// Initializes the field.
  const TagField({
    super.key,
    required this.label,
    required this.value,
    required this.load,
    required this.onChanged,
    this.enabled = true,
    this.suffix,
    this.validator,
    this.onSubmitted,
  });

  @override
  State<TagField> createState() => _TagFieldState();
}

class _TagFieldState extends State<TagField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Returns the known values containing the [text] or nothing, if the text
  /// already is a known value.
  Future<List<String>> _suggest(String text) async {
    var values = (await widget.load(text))
        .whereType<ModelBase>()
        .map((item) => item.getDisplayDescription())
        .where((value) => value.isNotEmpty)
        .toList();
    return values.contains(text) ? [] : values;
  }

  void _select(String value) {
    _controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return SuggestionField<String>(
      controller: _controller,
      suggest: _suggest,
      labelOf: (value) => value,
      isNamed: (value, text) => value.toLowerCase() == text.toLowerCase(),
      onSelected: _select,
      delay: _delay,
      builder: (context, focusNode) => TextFormField(
        controller: _controller,
        focusNode: focusNode,
        enabled: widget.enabled,
        decoration: InputDecoration(
          labelText: widget.label,
          suffixIcon: widget.suffix,
        ),
        onChanged: widget.onChanged,
        validator: widget.validator,
        autovalidateMode: AutovalidateMode.always,
        onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      ),
    );
  }
}

/// Number of known values suggested in a field.
const int suggestionsTake = 50;

/// Time without typing, after which the server is asked.
const Duration _delay = Duration(milliseconds: 250);

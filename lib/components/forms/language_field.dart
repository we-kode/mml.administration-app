import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/suggestion_field.dart';
import 'package:mml_admin/extensions/common/flag.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/library/language.dart';
import 'package:mml_admin/models/records/record_language.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/records/record_languages.dart';

/// Field of the languages of a record, which are chosen from the supported
/// languages.
class LanguageField extends StatefulWidget {
  /// Label of the field.
  final String label;

  /// The languages shown first, as stored in the record.
  final String? value;

  /// Loads the languages of the records, which are suggested first.
  final Future<ModelList> Function() load;

  /// Whether the languages can be changed.
  final bool enabled;

  /// Button at the end of the field.
  final Widget? suffix;

  /// Called with the changed languages or null without a language.
  final ValueChanged<String?> onChanged;

  /// Returns the error of the languages or null, if they are valid.
  final FormFieldValidator<String>? validator;

  /// Called when enter is pressed without a typed text.
  final VoidCallback? onSubmitted;

  /// Initializes the field.
  const LanguageField({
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
  State<LanguageField> createState() => _LanguageFieldState();
}

class _LanguageFieldState extends State<LanguageField> {
  final TextEditingController _controller = TextEditingController();
  late final List<RecordLanguage> _selected = RecordLanguage.parse(
    widget.value,
  );
  Set<RecordLanguage> _used = {};

  final GlobalKey<FormFieldState<String>> _field = GlobalKey();

  String get _languageCode => Localizations.localeOf(context).languageCode;

  @override
  void initState() {
    super.initState();
    _loadUsed();
  }

  /// Loads the languages of the records. Without them all languages are
  /// suggested by their name.
  Future<void> _loadUsed() async {
    try {
      var list = await widget.load();
      _used = {
        for (var language in list.whereType<Language>())
          ...RecordLanguage.parse(language.name),
      };
    } catch (_) {
      _used = {};
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Returns the languages matching the [text]: music and unknown, the
  /// languages of the records and the others, each sorted by name. Names
  /// starting with the text are the first ones.
  List<RecordLanguage> _suggest(String text) {
    var code = _languageCode;
    var searched = text.toLowerCase();
    int rank(RecordLanguage language) =>
        (searched.isEmpty ||
                language.name(code).toLowerCase().startsWith(searched)
            ? 0
            : 3) +
        (language.isExclusive
            ? 0
            : _used.contains(language)
            ? 1
            : 2);
    return [
      for (var language in recordLanguages)
        if (!_selected.contains(language) && language.matches(text)) language,
    ]..sort((a, b) {
      var order = rank(a).compareTo(rank(b));
      return order != 0 ? order : a.name(code).compareTo(b.name(code));
    });
  }

  void _add(RecordLanguage language) {
    _controller.clear();
    _change(() {
      _selected
        ..removeWhere((other) => language.isExclusive || other.isExclusive)
        ..add(language);
    });
  }

  void _change(VoidCallback change) {
    setState(change);
    var value = RecordLanguage.format(_selected);
    widget.onChanged(value);
    _field.currentState?.didChange(value);
    // The form does not see the text of the chips.
    FormPane.markChanged(context);
  }

  void _submit() {
    if (_controller.text.trim().isEmpty) {
      widget.onSubmitted?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: _field,
      initialValue: widget.value,
      enabled: widget.enabled,
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.always,
      builder: (field) => _createField(context, field.errorText),
    );
  }

  Widget _createField(BuildContext context, String? error) {
    return SuggestionField<RecordLanguage>(
      controller: _controller,
      suggest: _suggest,
      labelOf: (language) => language.name(_languageCode),
      leadingOf: (language) => language.flagSpan(context),
      isNamed: (language, text) => language.isNamed(text),
      onSelected: _add,
      onLeft: _controller.clear,
      builder: (context, focusNode) => ListenableBuilder(
        listenable: Listenable.merge([focusNode, _controller]),
        builder: (context, _) => GestureDetector(
          onTap: widget.enabled ? focusNode.requestFocus : null,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: widget.label,
              errorText: error,
              enabled: widget.enabled,
              suffixIcon: widget.suffix,
            ),
            isFocused: focusNode.hasFocus,
            isEmpty: _selected.isEmpty && _controller.text.isEmpty,
            child: Wrap(
              spacing: WkdSpace.s2,
              runSpacing: WkdSpace.s2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var language in _selected) _createChip(language),
                if (widget.enabled) _createInput(focusNode),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _createChip(RecordLanguage language) {
    var name = language.name(_languageCode);
    return InputChip(
      label: Text.rich(
        TextSpan(
          children: [
            language.flagSpan(context),
            TextSpan(text: ' $name'),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      tooltip: name,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      isEnabled: widget.enabled,
      onDeleted: widget.enabled
          ? () => _change(() => _selected.remove(language))
          : null,
    );
  }

  /// Creates the input, which is as wide as its text, so it only moves to the
  /// next line if there is no space left next to the languages.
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
          // Keeps the focus to choose further languages.
          onEditingComplete: _submit,
        ),
      ),
    ),
  );
}

/// Smallest width of the input next to the chosen languages (2rem).
const double _inputWidth = WkdSpace.s4 * 2;

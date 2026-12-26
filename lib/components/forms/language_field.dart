import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Field of a language, which offers the known languages and takes any other
/// language as text.
class LanguageField extends StatefulWidget {
  /// Label of the field.
  final String label;

  /// The language shown first.
  final String? value;

  /// Loads the known languages.
  final Future<ModelList> Function() load;

  /// Whether the language can be changed.
  final bool enabled;

  /// Called with the chosen or typed language.
  final ValueChanged<String?> onChanged;

  /// Initializes the field.
  const LanguageField({
    super.key,
    required this.label,
    required this.value,
    required this.load,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  State<LanguageField> createState() => _LanguageFieldState();
}

class _LanguageFieldState extends State<LanguageField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );
  List<String> _languages = [];

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
    widget
        .load()
        .then(
          (list) => list
              .whereType<ModelBase>()
              .map((language) => language.getDisplayDescription())
              .where((name) => name.isNotEmpty)
              .toSet()
              .toList(),
        )
        .catchError((_) => <String>[])
        .then((languages) {
          if (mounted) {
            setState(() => _languages = languages..sort());
          }
        });
  }

  void _changed() {
    var text = _controller.text.trim();
    widget.onChanged(text.isEmpty ? null : text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<String>(
      inputDecorationTheme: Theme.of(
        context,
      ).dropdownMenuTheme.inputDecorationTheme,
      controller: _controller,
      enabled: widget.enabled,
      label: Text(widget.label),
      expandedInsets: EdgeInsets.zero,
      requestFocusOnTap: true,
      enableFilter: true,
      menuHeight: _menuHeight,
      dropdownMenuEntries: [
        for (var language in _languages)
          DropdownMenuEntry(value: language, label: language),
      ],
    );
  }
}

/// Height of the menu of the languages, after which it scrolls (15rem).
const double _menuHeight = WkdSpace.s4 * 15;

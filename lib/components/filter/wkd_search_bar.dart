import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Search field of the app with its [shortcut] at its end, which a button
/// clearing the entered text replaces, and optional further [trailing]
/// widgets. In a dialog it looks like an input field, so it stands out from
/// the dialog.
class WkdSearchBar extends StatefulWidget {
  /// Controller of the text; the bar creates one, if null.
  final TextEditingController? controller;

  /// Focus of the field.
  final FocusNode? focusNode;

  /// Called with the text, when it changes or is cleared.
  final ValueChanged<String>? onChanged;

  /// Hint of the shortcut focusing the field, shown while it is empty.
  final Widget? shortcut;

  /// Widgets after the clear button.
  final List<Widget> trailing;

  /// Initializes the bar.
  const WkdSearchBar({
    super.key,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.shortcut,
    this.trailing = const [],
  });

  @override
  State<WkdSearchBar> createState() => _WkdSearchBarState();
}

class _WkdSearchBarState extends State<WkdSearchBar> {
  TextEditingController? _own;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  bool get _inDialog => context.findAncestorWidgetOfExactType<Dialog>() != null;

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) => SearchBar(
        // Dialogs lie on the surface of the bar, so there it looks like the
        // input fields: the lowest surface with an outline.
        backgroundColor: _inDialog
            ? WidgetStatePropertyAll(colors.surfaceContainerLowest)
            : null,
        side: _inDialog
            ? WidgetStatePropertyAll(BorderSide(color: colors.outline))
            : null,
        controller: _controller,
        focusNode: widget.focusNode,
        onChanged: widget.onChanged,
        hintText: locales.search,
        leading: const Icon(Symbols.search),
        trailing: [
          if (value.text.isNotEmpty)
            IconButton(
              onPressed: _clear,
              icon: const Icon(Symbols.close),
              tooltip: locales.clearSearch,
            )
          else
            ?widget.shortcut,
          ...widget.trailing,
        ],
      ),
    );
  }
}

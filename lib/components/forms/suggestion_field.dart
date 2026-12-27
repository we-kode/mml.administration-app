import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Text input with a list of suggestions, which is filtered while typing.
///
/// The only suggestion or the one named exactly like the text is highlighted
/// and taken with tab or enter. Other suggestions are chosen with the arrow
/// keys or the mouse. Escape closes the list and keeps the text.
class SuggestionField<T extends Object> extends StatefulWidget {
  /// Controller of the text.
  final TextEditingController controller;

  /// Returns the suggestions for the typed text.
  final FutureOr<List<T>> Function(String text) suggest;

  /// Returns the label of a suggestion.
  final String Function(T option) labelOf;

  /// Returns the text shown before the label of a suggestion.
  final InlineSpan Function(T option)? leadingOf;

  /// Whether a suggestion is named exactly like the typed text.
  final bool Function(T option, String text) isNamed;

  /// Called with the chosen suggestion.
  final ValueChanged<T> onSelected;

  /// Called when the input loses the focus.
  final VoidCallback? onLeft;

  /// Whether the suggestions are also shown when a field with text gets the
  /// focus.
  final bool suggestOnFocus;

  /// Time without typing, after which the suggestions are loaded.
  final Duration delay;

  /// Builds the input with the given focus node.
  final Widget Function(BuildContext context, FocusNode focusNode) builder;

  /// Initializes the field.
  const SuggestionField({
    super.key,
    required this.controller,
    required this.suggest,
    required this.labelOf,
    required this.isNamed,
    required this.onSelected,
    required this.builder,
    this.leadingOf,
    this.onLeft,
    this.suggestOnFocus = false,
    this.delay = Duration.zero,
  });

  @override
  State<SuggestionField<T>> createState() => _SuggestionFieldState<T>();
}

class _SuggestionFieldState<T extends Object>
    extends State<SuggestionField<T>> {
  final OverlayPortalController _menu = OverlayPortalController();
  final ScrollController _scroll = ScrollController();
  late final FocusNode _focusNode = FocusNode(onKeyEvent: _onKey);
  late String _text = widget.controller.text;
  List<T> _options = [];
  int? _highlighted;
  Timer? _timer;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onText);
    _focusNode.addListener(_onFocus);
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.controller.removeListener(_onText);
    _focusNode.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onText() {
    if (widget.controller.text == _text) {
      return;
    }

    _text = widget.controller.text;
    if (_focusNode.hasFocus) {
      _load(widget.delay);
    }
  }

  void _onFocus() {
    if (!_focusNode.hasFocus) {
      _close();
      widget.onLeft?.call();
    } else if (_text.isEmpty || widget.suggestOnFocus) {
      _load(Duration.zero);
    }
  }

  /// Loads the suggestions after the [delay]. The highlight belongs to the
  /// previous text, so it is removed at once.
  void _load(Duration delay) {
    _timer?.cancel();
    var request = ++_request;
    setState(() => _highlighted = null);
    if (delay == Duration.zero) {
      _suggest(request);
    } else {
      _timer = Timer(delay, () => _suggest(request));
    }
  }

  void _suggest(int request) {
    var text = _text.trim();
    var options = widget.suggest(text);
    if (options is List<T>) {
      _show(text, options);
      return;
    }

    options.catchError((_) => <T>[]).then((options) {
      if (mounted && request == _request && _focusNode.hasFocus) {
        _show(text, options);
      }
    });
  }

  void _show(String text, List<T> options) {
    var exact = options.indexWhere((option) => widget.isNamed(option, text));
    setState(() {
      _options = options;
      _highlighted = text.isEmpty
          ? null
          : options.length == 1
          ? 0
          : exact < 0
          ? null
          : exact;
    });
    options.isEmpty ? _menu.hide() : _menu.show();
    _scrollToHighlighted();
  }

  void _close() {
    _timer?.cancel();
    _request++;
    _highlighted = null;
    if (_menu.isShowing) {
      _menu.hide();
    }
  }

  void _select(T option) {
    _close();
    widget.onSelected(option);
    // A chosen text is no typed one, so it is not searched again.
    _text = widget.controller.text;
    if (widget.suggestOnFocus) {
      _close();
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }

    var key = event.logicalKey;
    if (!_menu.isShowing) {
      if (key == LogicalKeyboardKey.arrowDown) {
        _load(Duration.zero);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    var highlighted = _highlighted;
    if (key == LogicalKeyboardKey.arrowDown) {
      _highlight(((highlighted ?? -1) + 1) % _options.length);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _highlight(((highlighted ?? 0) - 1) % _options.length);
    } else if (key == LogicalKeyboardKey.escape) {
      _close();
    } else if (highlighted != null &&
        !HardwareKeyboard.instance.isShiftPressed &&
        (key == LogicalKeyboardKey.tab ||
            key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter)) {
      _select(_options[highlighted]);
    } else {
      return KeyEventResult.ignored;
    }

    return KeyEventResult.handled;
  }

  void _highlight(int index) {
    setState(() => _highlighted = index);
    _scrollToHighlighted();
  }

  void _scrollToHighlighted() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) {
        return;
      }

      var position = _scroll.position;
      var top = (_highlighted ?? 0) * _itemHeight;
      if (top < position.pixels) {
        _scroll.jumpTo(top);
      } else if (top + _itemHeight >
          position.pixels + position.viewportDimension) {
        _scroll.jumpTo(top + _itemHeight - position.viewportDimension);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _menu,
      overlayChildBuilder: _createMenu,
      child: widget.builder(context, _focusNode),
    );
  }

  /// Creates the list below the field or above it, if there is more space.
  Widget _createMenu(BuildContext context, OverlayChildLayoutInfo info) {
    var field = MatrixUtils.transformRect(
      info.childPaintTransform,
      Offset.zero & info.childSize,
    );
    var below = info.overlaySize.height - field.bottom - WkdSpace.s2;
    var above = field.top - WkdSpace.s2;
    var isBelow = below >= _menuHeight || below >= above;
    var space = isBelow ? below : above;
    return Stack(
      children: [
        Positioned(
          left: field.left,
          width: field.width,
          top: isBelow ? field.bottom : null,
          bottom: isBelow ? null : info.overlaySize.height - field.top,
          child: TextFieldTapRegion(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: space.clamp(_itemHeight, _menuHeight),
              ),
              child: _createList(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _createList(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    return Material(
      elevation: 3,
      color: colors.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(WkdShape.medium),
      child: ListView.builder(
        controller: _scroll,
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemExtent: _itemHeight,
        itemCount: _options.length,
        itemBuilder: (context, index) {
          var option = _options[index];
          var label = widget.labelOf(option);
          var isHighlighted = index == _highlighted;
          var color = isHighlighted
              ? colors.onSecondaryContainer
              : colors.onSurface;
          return Semantics(
            button: true,
            selected: isHighlighted,
            child: Tooltip(
              message: label,
              waitDuration: _tooltipDelay,
              child: InkWell(
                canRequestFocus: false,
                onTap: () => _select(option),
                child: Ink(
                  color: isHighlighted ? colors.secondaryContainer : null,
                  padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s3),
                  child: Row(
                    spacing: WkdSpace.s3,
                    children: [
                      if (widget.leadingOf != null)
                        SizedBox(
                          width: _leadingWidth,
                          child: Text.rich(
                            widget.leadingOf!(option),
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.visible,
                            style: TextStyle(color: color),
                          ),
                        ),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: color),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Height of a suggestion (3rem).
const double _itemHeight = WkdSpace.s4 * 3;

/// Height of the list, after which it scrolls (15rem).
const double _menuHeight = WkdSpace.s4 * 15;

/// Width of the text before the labels, so the labels are aligned (2.5rem).
const double _leadingWidth = WkdSpace.s4 * 2.5;

const Duration _tooltipDelay = Duration(milliseconds: 500);

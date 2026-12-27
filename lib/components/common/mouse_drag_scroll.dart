import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the scrollable [child] also be scrolled by dragging it with the mouse,
/// for areas that scroll sideways. Elsewhere dragging the mouse selects text.
class MouseDragScroll extends StatelessWidget {
  /// The scrollable content.
  final Widget child;

  /// Initializes the widget.
  const MouseDragScroll({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    var behavior = ScrollConfiguration.of(context);
    return ScrollConfiguration(
      behavior: behavior.copyWith(
        dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
      ),
      child: child,
    );
  }
}

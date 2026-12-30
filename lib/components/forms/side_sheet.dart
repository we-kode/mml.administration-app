import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_state.dart';
import 'package:mml_admin/theme/wkd_breakpoint.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Shows the widget of the [builder] next to the page in the side pane of the
/// main screen, while it is available. Otherwise it is
/// shown in a modal sheet at the right side of the window, which fills the
/// window below the expanded breakpoint. Returns the value the form is closed
/// with. With [reopen] the side pane keeps the form open after it was saved,
/// see [SidePaneController.open]. Lists mark the item with the [itemId], while
/// its form is shown in the side pane. With [modal] the form is always shown in
/// the modal sheet above everything, e.g. for an action on the selection of
/// a list.
Future<T?> showSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool reopen = false,
  bool modal = false,
  Object? itemId,
}) {
  var pane = modal
      ? null
      : Provider.of<SidePaneController?>(context, listen: false);
  if (pane != null && pane.available) {
    return pane.open<T>(context, builder, reopen: reopen, itemId: itemId);
  }

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierColor: Theme.of(
      context,
    ).colorScheme.scrim.withValues(alpha: WkdState.scrim),
    transitionDuration: const Duration(milliseconds: 250),
    pageBuilder: (context, animation, secondaryAnimation) {
      var width = MediaQuery.sizeOf(context).width;
      var full = width < WkdBreakpoint.expanded;
      var radius = const Radius.circular(WkdShape.extraLarge);
      return Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: full ? width : _sheetWidth.clamp(0, width * _maxShare),
          child: Material(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            shape: full
                ? const RoundedRectangleBorder()
                : RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: radius,
                      bottomLeft: radius,
                    ),
                  ),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(child: Builder(builder: builder)),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      var curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}

/// Width of the sheet on wide windows.
const double _sheetWidth = WkdSize.pane;

/// Largest share of the window width the sheet takes.
const double _maxShare = 0.9;

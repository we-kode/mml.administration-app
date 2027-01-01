import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:provider/provider.dart';

/// Shows the page of the [route], with its [section] if it has several, and
/// opens the form of the [builder] next to it. The page marks the item with
/// the [itemId]. Nothing happens, if the admin keeps unsaved changes of the
/// shown form. A form in a modal sheet, which covers the pages of a narrow
/// window, opens the other form above itself.
Future<void> showAreaForm({
  required BuildContext context,
  required String route,
  required WidgetBuilder builder,
  Enum? section,
  Object? itemId,
}) async {
  var main = Provider.of<MainViewModel?>(context, listen: false);
  var target = context;
  if (main != null) {
    if (!await main.select(route, section: section)) {
      return;
    }

    // The main screen closes the form of the left page after the next frame.
    await WidgetsBinding.instance.endOfFrame;
    var page = main.pageNavigatorKey.currentContext;
    if (page == null) {
      return;
    }
    target = page;
  }

  if (target.mounted) {
    await showSideSheet<bool>(
      context: target,
      reopen: true,
      itemId: itemId,
      builder: builder,
    );
  }
}

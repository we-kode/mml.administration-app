import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/common/router.dart';

/// Shows a progress indicator overlay.
///
/// This method can be used to show an overlay for asynchronous actions and
/// prevent user interaction during requests.
void showProgressIndicator() {
  showDialog(
    barrierDismissible: false,
    context: RouterService.getInstance().navigatorKey.currentContext!,
    builder: (BuildContext context) {
      return const Center(child: CircularProgressIndicator());
    },
  );
}

/// Runs the [action] while the progress indicator overlay blocks the app and
/// removes the overlay afterwards, also when the action fails.
Future<T> withProgress<T>(Future<T> Function() action) async {
  showProgressIndicator();
  try {
    return await action();
  } finally {
    RouterService.getInstance().navigatorKey.currentState!.pop();
  }
}

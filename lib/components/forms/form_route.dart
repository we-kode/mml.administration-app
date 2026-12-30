import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/common/messenger.dart';

/// Route of a form, which can stay open after saving. With [keepOpen],
/// popping the route with true while the form has unsaved changes confirms
/// the save with a message instead of closing the form.
class FormRoute<T> extends PageRouteBuilder<T> {
  /// Whether saving keeps the form open.
  final bool keepOpen;

  /// Called after a save, which kept the form open.
  final VoidCallback? onSaved;

  /// Whether the form has unsaved changes, kept up to date by the form.
  bool dirty = false;

  /// Number of saves, which kept the form open.
  final ValueNotifier<int> saves = ValueNotifier(0);

  /// Initializes the route of the form built by the [builder].
  FormRoute({
    required WidgetBuilder builder,
    this.keepOpen = true,
    this.onSaved,
  }) : super(
         pageBuilder: (context, _, _) => builder(context),
         transitionDuration: Duration.zero,
         reverseTransitionDuration: Duration.zero,
       );

  @override
  bool didPop(T? result) {
    if (!keepOpen || result != true || !dirty) {
      return super.didPop(result);
    }

    dirty = false;
    saves.value++;
    onSaved?.call();
    var messenger = MessengerService.getInstance();
    messenger.showMessage(messenger.saved);
    return false;
  }

  @override
  void dispose() {
    saves.dispose();
    super.dispose();
  }
}

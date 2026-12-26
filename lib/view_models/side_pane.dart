import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/discard_dialog.dart';
import 'package:mml_admin/components/forms/form_route.dart';

/// Pane at the right of the page, which shows one form next to the list
/// while the window is wide enough. The list stays usable: opening another
/// form replaces the shown one after asking to discard unsaved changes.
class SidePaneController extends ChangeNotifier {
  GlobalKey<NavigatorState>? _navigator;
  WidgetBuilder? _builder;
  Completer<Object?>? _result;
  bool _reopen = false;
  bool _saved = false;
  Route<Object?>? _current;
  bool _disposed = false;

  /// Whether the window is wide enough to show the pane next to the page.
  bool wide = false;

  /// Whether the shown form has unsaved changes.
  final ValueNotifier<bool> dirty = ValueNotifier(false);

  /// Number of saves of forms that stayed open. Lists listen to it to load
  /// the changes.
  final ValueNotifier<int> saves = ValueNotifier(0);

  /// Whether a form is shown.
  bool get isOpen => _navigator != null;

  /// Navigator of the shown form.
  GlobalKey<NavigatorState>? get navigator => _navigator;

  /// Shows the form of the [builder] in the pane and returns the value the
  /// form is closed with. With [reopen], saving with the result true keeps
  /// the form open, confirms the save and counts it in [saves]; the form is
  /// closed with true then, once it is closed. Returns null without opening
  /// the form, if the admin keeps the unsaved changes of the shown form.
  Future<T?> open<T>(
    BuildContext context,
    WidgetBuilder builder, {
    bool reopen = false,
  }) async {
    if (isOpen && dirty.value && !await showDiscardDialog(context)) {
      return null;
    }

    _complete(_saved ? true : null);
    _saved = false;
    var result = Completer<Object?>();
    _result = result;
    _builder = builder;
    _reopen = reopen;
    dirty.value = false;
    _navigator = GlobalKey<NavigatorState>();
    _notify();
    var value = await result.future;
    return value is T ? value : null;
  }

  /// Returns the routes of a newly shown form: an empty route below the
  /// route of the form, so the form can close itself by popping its route.
  List<Route<dynamic>> initialRoutes() {
    var empty = PageRouteBuilder<void>(
      pageBuilder: (context, _, _) => const SizedBox.shrink(),
      transitionDuration: Duration.zero,
    );
    return [empty, _formRoute()];
  }

  /// Closes the shown form without asking.
  void close() {
    if (!isOpen) {
      return;
    }

    _complete(_saved ? true : null);
    _navigator = null;
    _builder = null;
    dirty.value = false;
    _notify();
  }

  Route<Object?> _formRoute() {
    var route = FormRoute<Object?>(
      builder: (context) => _builder!(context),
      keepOpen: _reopen,
      onSaved: () {
        _saved = true;
        dirty.value = false;
        saves.value++;
      },
    );
    _current = route;
    route.popped.then((value) => _onPopped(route, value));
    return route;
  }

  void _onPopped(Route<Object?> route, Object? value) {
    if (_disposed || !isOpen || route != _current) {
      return;
    }

    _complete(value ?? (_saved ? true : null));
    close();
  }

  void _complete(Object? value) {
    var result = _result;
    _result = null;
    if (result != null && !result.isCompleted) {
      result.complete(value);
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _complete(null);
    dirty.dispose();
    saves.dispose();
    super.dispose();
  }
}

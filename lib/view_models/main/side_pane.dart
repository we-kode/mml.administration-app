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

  /// Whether forms are shown in the pane: while the window is wide enough or
  /// a form is still open in it.
  bool get available => wide || isOpen;

  /// Whether the shown form has unsaved changes.
  final ValueNotifier<bool> dirty = ValueNotifier(false);

  /// Number of saves of forms that stayed open. Lists listen to it to load
  /// the changes.
  final ValueNotifier<int> saves = ValueNotifier(0);

  /// Identifier of the item, whose form is shown, or null. Lists mark it.
  Object? get openId => _openId;
  Object? _openId;

  /// Identifier of the item, whose form is opened next.
  Object? nextId;

  /// Whether a form is shown.
  bool get isOpen => _navigator != null;

  /// Navigator of the shown form.
  GlobalKey<NavigatorState>? get navigator => _navigator;

  /// Shows the form of the [builder] in the pane and returns the value the
  /// form is closed with. With [reopen], saving with the result true keeps
  /// the form open, confirms the save and counts it in [saves]; the form is
  /// closed with true then, once it is closed. Returns null without opening
  /// the form, if the admin keeps the unsaved changes of the shown form. The
  /// [itemId] identifies the item of the form, [nextId] by default.
  Future<T?> open<T>(
    BuildContext context,
    WidgetBuilder builder, {
    bool reopen = false,
    Object? itemId,
  }) async {
    var id = itemId ?? nextId;
    nextId = null;
    if (isOpen && dirty.value && !await showDiscardDialog(context)) {
      return null;
    }

    _complete(_saved ? true : null);
    _saved = false;
    var result = Completer<Object?>();
    _result = result;
    _builder = builder;
    _reopen = reopen;
    _openId = id;
    dirty.value = false;
    _navigator = GlobalKey<NavigatorState>();
    _notify();
    var value = await result.future;
    return value is T ? value : null;
  }

  /// Marks the item with the [id] as the shown one, after the open form
  /// changed to it itself.
  void mark(Object id) {
    _openId = id;
    _notify();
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

  /// Closes the shown form before the page is left. Returns false and keeps
  /// the form, if the admin keeps its unsaved changes.
  Future<bool> leave(BuildContext context) async {
    if (isOpen && dirty.value && !await showDiscardDialog(context)) {
      return false;
    }

    close();
    return true;
  }

  /// Closes the shown form without asking.
  void close() {
    if (!isOpen) {
      return;
    }

    _complete(_saved ? true : null);
    _navigator = null;
    _builder = null;
    _openId = null;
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

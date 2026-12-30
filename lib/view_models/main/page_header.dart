import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// Search and actions of the shown page, which the page header of the main
/// screen shows.
class PageHeaderViewModel extends ChangeNotifier with DisposableNotifier {
  /// Focus of the search field, which the shortcut to search requests.
  final FocusNode searchFocus = FocusNode();

  Object? _owner;
  TextEditingController? _search;
  ValueChanged<String>? _onSearch;
  List<Widget> _actions = const [];
  Widget? _content;
  int? _count;
  String? _title;
  Widget? _heading;
  Widget? _navigation;

  /// Controller of the search of the shown page or null, if it has none.
  TextEditingController? get search => _search;

  /// Called when the search text changes.
  ValueChanged<String>? get onSearch => _onSearch;

  /// Actions of the shown page.
  List<Widget> get actions => _actions;

  /// Controls of the shown page, e.g. its period, shown in place of the
  /// search.
  Widget? get content => _content;

  /// Number of the entries of the shown page, if it has a list.
  int? get count => _count;

  /// Title of the shown page in place of the title of its route, e.g. the
  /// shown part of the page.
  String? get title => _title;

  /// Content of the shown page in place of the title and the [count], e.g. to
  /// go back from a part of the page.
  Widget? get heading => _heading;

  /// Navigation of the parts of the shown page, shown in place of the
  /// navigation of the main area, e.g. the categories of the settings.
  Widget? get navigation => _navigation;

  /// Shows the [title] or the [heading], the [navigation], the [search] or the [content], the
  /// [actions] and the [count] of the entries of the page of the [owner]. The
  /// header is updated after the current frame, so pages may call this while
  /// they are built.
  void show(
    Object owner, {
    TextEditingController? search,
    ValueChanged<String>? onSearch,
    List<Widget> actions = const [],
    Widget? content,
    int? count,
    String? title,
    Widget? heading,
    Widget? navigation,
  }) {
    scheduleMicrotask(() {
      if (disposed) {
        return;
      }

      _owner = owner;
      _search = search;
      _onSearch = onSearch;
      _actions = actions;
      _content = content;
      _count = count;
      _title = title;
      _heading = heading;
      _navigation = navigation;
      notifyListeners();
    });
  }

  /// Removes the search and actions of the page of the [owner], if they are
  /// still shown.
  void hide(Object owner) {
    scheduleMicrotask(() {
      if (disposed || _owner != owner) {
        return;
      }

      _owner = null;
      _search = null;
      _onSearch = null;
      _actions = const [];
      _content = null;
      _count = null;
      _title = null;
      _heading = null;
      _navigation = null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    searchFocus.dispose();
    super.dispose();
  }
}

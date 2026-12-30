import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/selection_row.dart';
import 'package:mml_admin/components/lists/list_message.dart';
import 'package:mml_admin/components/filter/wkd_search_bar.dart';
import 'package:mml_admin/components/common/info_tooltip.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Scrollable list of items, e.g. groups or devices, with a checkbox each,
/// which marks the chosen items, below a search and an optional hint.
/// As the content of a tab of a [FormPane] the list takes the whole height.
class SelectionChecklist extends StatefulWidget {
  /// Loads all items, which are searched in the list.
  final Future<ModelList> Function()? load;

  /// Loads the first items matching the filter, for lists too long to be
  /// loaded at once. The chosen items then stay on top.
  final Future<ModelList> Function(String? filter)? search;

  /// The chosen items.
  final List<ModelBase> selected;

  /// Whether items can be chosen and removed.
  final bool editable;

  /// Called with the chosen items, when they changed.
  final ValueChanged<List<ModelBase>> onChanged;

  /// Hint above the list.
  final String? label;

  /// Explanation of the list, shown by an info icon after the [label].
  final String? info;

  /// Initializes the list with either [load] or [search].
  const SelectionChecklist({
    super.key,
    this.load,
    this.search,
    required this.selected,
    required this.onChanged,
    this.editable = true,
    this.label,
    this.info,
  }) : assert((load == null) != (search == null));

  /// Returns the identifiers of the items chosen in the list of [element],
  /// so a form can tell, whether the choice changed.
  static String valueOf(StatefulElement element) =>
      (element.state as _SelectionChecklistState)._value;

  @override
  State<SelectionChecklist> createState() => _SelectionChecklistState();
}

class _SelectionChecklistState extends State<SelectionChecklist> {
  late List<ModelBase> _selected = List.of(widget.selected);
  List<ModelBase>? _all;
  String _search = '';
  Timer? _debounce;
  int _request = 0;
  bool _failed = false;
  String? _filter;

  @override
  void initState() {
    super.initState();
    _fetch(null);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _fetch(String? filter) {
    final request = ++_request;
    _filter = filter;
    (widget.search?.call(filter) ?? widget.load!())
        .then((items) => (items.whereType<ModelBase>().toList(), false))
        .catchError((_) => (<ModelBase>[], true))
        .then((result) {
          if (mounted && request == _request) {
            setState(() {
              _all = result.$1;
              _failed = result.$2;
            });
          }
        });
  }

  void _onSearch(String value) {
    setState(() => _search = value);
    if (widget.search == null) {
      return;
    }
    _debounce?.cancel();
    _debounce = Timer(
      _searchDelay,
      () => _fetch(value.trim().isEmpty ? null : value.trim()),
    );
  }

  String get _value =>
      (_selected.map((item) => '${item.getIdentifier()}').toList()..sort())
          .join(',');

  bool _isSelected(ModelBase item) => _selected.any(
    (selected) => selected.getIdentifier() == item.getIdentifier(),
  );

  void _toggle(ModelBase item, bool selected) {
    setState(() {
      _selected = [
        for (var other in _selected)
          if (other.getIdentifier() != item.getIdentifier()) other,
        if (selected) item,
      ];
    });
    widget.onChanged(_selected);
  }

  List<ModelBase>? _shown() {
    final all = _all;
    if (all == null) {
      return null;
    }
    if (widget.search != null) {
      final ids = {for (var item in all) item.getIdentifier()};
      return [
        for (var item in _selected)
          if (!ids.contains(item.getIdentifier())) item,
        ...all,
      ];
    }
    final search = _search.toLowerCase();
    return all
        .where(
          (item) => item.getDisplayDescription().toLowerCase().contains(search),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, c) => _build(c.hasBoundedHeight));

  Widget _build(bool fill) {
    var theme = Theme.of(context);
    var shown = _shown();
    var label = widget.label;
    var info = widget.info;

    Widget items = shown == null
        ? const Padding(
            padding: EdgeInsets.all(WkdSpace.s4),
            child: Center(child: CircularProgressIndicator()),
          )
        : shown.isEmpty
        ? ListMessage(
            failed: _failed,
            onReload: _failed
                ? () {
                    setState(() => _all = null);
                    _fetch(_filter);
                  }
                : null,
          )
        : ListView(
            shrinkWrap: !fill,
            padding: const EdgeInsets.symmetric(vertical: WkdSpace.s1),
            children: [
              for (var item in shown)
                SelectionRow(
                  label: item.getDisplayDescription(),
                  selected: _isSelected(item),
                  onToggle: widget.editable
                      ? () => _toggle(item, !_isSelected(item))
                      : null,
                ),
            ],
          );

    return Column(
      mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: WkdSpace.s2),
          child: WkdSearchBar(onChanged: _onSearch),
        ),
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: WkdSpace.s2),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (info != null) InfoTooltip(message: info),
              ],
            ),
          ),
        if (fill)
          Expanded(
            child: shown != null && shown.isEmpty
                ? Center(child: items)
                : items,
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: _maxHeight),
            child: items,
          ),
      ],
    );
  }
}

/// Height of the list, after which it scrolls (15rem).
const double _maxHeight = WkdSpace.s4 * 15;

/// Time after the last key stroke, before the search is sent.
const Duration _searchDelay = Duration(milliseconds: 300);

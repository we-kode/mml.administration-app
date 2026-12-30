import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/lists/selection_row.dart';
import 'package:mml_admin/components/lists/list_message.dart';
import 'package:mml_admin/components/filter/wkd_search_bar.dart';
import 'package:mml_admin/components/dialogs/dialog_primary_button.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/lists/lazy_list_loader.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Function to load data with the passed [filter] starting from [offset] and
/// loading an amount of [take] data.
typedef LoadDataFunction =
    Future<ModelList> Function({String? filter, int? offset, int? take});

/// Function to load initial data.
typedef LoadInitialDataFunction = Future<List<dynamic>> Function();

/// A dialog including a selection list.
///
/// The list supports async loading of data, when necessary in chunks.
class AsyncSelectListDialog extends StatefulWidget {
  /// Function to load data with the passed [filter], starting from [offset] and
  /// loading an amount of [take] data.
  final LoadDataFunction loadData;

  /// List of initial selected values.
  final List<dynamic> initialSelected;

  /// Indicates whether the checkboxes are in three state mode. If used, the loadInitial function must be provided.
  final bool threeState;

  /// Loads initial data. If set the initialSelected field will be ignored.
  final LoadInitialDataFunction? loadInitial;

  /// Whether the selected values are initially excluded. If set, the dialog
  /// offers to exclude the selected values and returns the selected values
  /// and whether they are excluded as record `(List<dynamic>, bool)`.
  final bool? initialExcluded;

  /// Title of the form, which shows the list in a side sheet instead of a
  /// dialog.
  final String? title;

  /// Initializes the list view.
  const AsyncSelectListDialog({
    super.key,
    required this.loadData,
    required this.initialSelected,
    this.threeState = false,
    this.loadInitial,
    this.initialExcluded,
    this.title,
  });

  /// Shows a form titled [title] in a modal side sheet to assign the items, which
  /// [loadData] loads, to the chosen entries of a list. The items assigned to
  /// some of the entries, which [loadInitial] loads, are shown as partly
  /// selected. Returns the identifiers of the initially assigned items still
  /// partly selected and of the chosen items, or null, if the form was closed.
  static Future<(List<T>, List<T>)?> assign<T>(
    BuildContext context, {
    required String title,
    required LoadDataFunction loadData,
    required Future<List<T>> Function() loadInitial,
  }) async {
    var result = await showSideSheet<Object>(
      context: context,
      modal: true,
      builder: (context) => AsyncSelectListDialog(
        title: title,
        loadData: loadData,
        initialSelected: const [],
        threeState: true,
        loadInitial: loadInitial,
      ),
    );
    return result is List
        ? (List<T>.from(result[0]), List<T>.from(result[1]))
        : null;
  }

  @override
  State<AsyncSelectListDialog> createState() => _AsyncSelectListDialogState();
}

class _AsyncSelectListDialogState extends State<AsyncSelectListDialog> {
  /// Loader of the lazy loaded items.
  late final LazyListLoader _loader = LazyListLoader(
    load: (offset, take) =>
        widget.loadData(filter: _filter, offset: offset, take: take),
    onChanged: (apply) {
      if (mounted) {
        setState(apply);
      }
    },
  );

  /// Filter to send to the sever.
  String? _filter;

  /// Identifiers of the selected items in the list.
  List<dynamic> _selectedValues = [];

  /// Identifiers of the initial selected items in the list.
  List<dynamic> _initialSelectedValues = [];

  /// Whether the selected items are excluded.
  bool _excluded = false;

  @override
  void initState() {
    _excluded = widget.initialExcluded ?? false;
    if (widget.threeState && widget.loadInitial == null) {
      throw Exception("If threeState is set provide ladInitialFunction");
    }

    if (widget.threeState) {
      var dataFuture = widget.loadInitial!();

      dataFuture.then((value) {
        if (!mounted) {
          return;
        }

        setState(() {
          _initialSelectedValues = value;
        });
      });
    } else {
      _selectedValues = widget.initialSelected.toList();
    }

    _reloadData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var list = Column(
      children: [
        // List header with filter and action buttons.
        _createListHeaderWidget(),

        // List, loading indicator or no data widget.
        Expanded(
          child: _loader.isLoading
              ? _createLoadingWidget()
              : (_items!.totalCount > 0
                    ? _createListViewWidget()
                    : _createNoDataWidget()),
        ),
      ],
    );

    var title = widget.title;
    if (title != null) {
      return FormPane(
        title: title,
        saveLabel: AppLocalizations.of(context)!.assignTo,
        requireChange: false,
        fill: true,
        onClose: () => Navigator.pop(context),
        onSave: () => Navigator.pop(context, _result),
        child: list,
      );
    }

    return AlertDialog(
      content: SizedBox(
        height: MediaQuery.of(context).size.height * 0.4,
        width: max(MediaQuery.of(context).size.width * 0.2, 360),
        child: list,
      ),
      actions: _createActions(context),
    );
  }

  /// The value the list is closed with, when the selection is applied.
  Object get _result => widget.threeState
      ? [_initialSelectedValues, _selectedValues]
      : widget.initialExcluded != null
      ? (_selectedValues, _excluded)
      : _selectedValues;

  /// Stores the identifier of the item at the [index] or removes it, when
  /// the identifier was in the list of selected items.
  void _onItemChecked(int index) {
    if (_selectedValues.contains(_items![index]?.getIdentifier())) {
      _selectedValues.remove(_items![index]?.getIdentifier());

      if (widget.threeState) {
        _initialSelectedValues.remove(_items![index]?.getIdentifier());
      }
    } else if (_items![index] != null) {
      _selectedValues.add(_items![index]!.getIdentifier());
    }

    setState(() {
      _selectedValues = _selectedValues;
    });
  }

  /// Lazy loaded items.
  ModelList? get _items => _loader.items;

  /// Reloads the data starting from the beginning.
  void _reloadData() {
    if (!mounted) {
      return;
    }

    _loader.reload();
  }

  /// Creates a loading indicator widget.
  Widget _createLoadingWidget() {
    return const Center(child: CircularProgressIndicator());
  }

  /// Creates a widget that will be shown, if no data were loaded or an error
  /// occurred during loading of data.
  Widget _createNoDataWidget() => ListMessage(onReload: _reloadData);

  /// Creates the search of the list, the same as the search of the pages,
  /// with the switch excluding the selection at its end.
  Widget _createListHeaderWidget() {
    var locales = AppLocalizations.of(context)!;
    return WkdSearchBar(
      trailing: [
        if (widget.initialExcluded != null)
          IconButton(
            isSelected: _excluded,
            icon: const Icon(Symbols.filter_list),
            selectedIcon: Icon(
              Symbols.filter_list_off,
              color: Theme.of(context).colorScheme.primary,
            ),
            tooltip: locales.excludeSelectionDescription,
            onPressed: () => setState(() => _excluded = !_excluded),
          ),
      ],
      onChanged: (filterText) {
        setState(() {
          _filter = filterText;
        });

        _reloadData();
      },
    );
  }

  /// Creates the list view widget.
  Widget _createListViewWidget() {
    return ListView.builder(
      itemBuilder: (context, index) {
        _loader.request(index);
        return _createListTile(index);
      },
      itemCount: _items?.totalCount ?? 0,
    );
  }

  /// Creates a tile widget for one list item at the given [index].
  Widget _createListTile(int index) {
    var item = _items![index];

    if (item == null) {
      return _createLoadingTile();
    }

    return SelectionRow(
      label: item.getDisplayDescription(),
      selected: _selectedValues.contains(item.getIdentifier()),
      partly:
          widget.threeState &&
          _initialSelectedValues.contains(item.getIdentifier()),
      onToggle: () => _onItemChecked(index),
    );
  }

  /// Creates a list tile widget for a not loaded list item.
  Widget _createLoadingTile() {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      highlightColor: Theme.of(context).colorScheme.surface,
      child: ListTile(
        title: Stack(
          children: [
            Container(
              width: WkdSpace.s4 * 12.5,
              height: WkdSpace.s4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface,
                borderRadius: BorderRadius.circular(WkdShape.extraSmall),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Creates a list of action widgets that should be shown at the bottom of the dialog.
  List<Widget> _createActions(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return [
      TextButton(
        onPressed: () => Navigator.pop(context, null),
        child: Text(locales.cancel),
      ),
      DialogPrimaryButton(
        onPressed: () => Navigator.pop(context, _result),
        label: locales.apply,
      ),
    ];
  }
}

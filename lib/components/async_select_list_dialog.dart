import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/horizontal_spacer.dart';
import 'package:mml_admin/components/lazy_list_loader.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:shimmer/shimmer.dart';

/// Function to load data with the passed [filter] starting from [offset] and
/// loading an amount of [take] data.
typedef LoadDataFunction =
    Future<ModelList> Function({String? filter, int? offset, int? take});

/// Function to load initial data.
typedef LoadInitialDataFunction = Future<List<String>> Function();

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

  /// Initializes the list view.
  const AsyncSelectListDialog({
    super.key,
    required this.loadData,
    required this.initialSelected,
    this.threeState = false,
    this.loadInitial,
    this.initialExcluded,
  });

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
    return AlertDialog(
      content: SizedBox(
        height: MediaQuery.of(context).size.height * 0.4,
        width: max(MediaQuery.of(context).size.width * 0.2, 360),
        child: Column(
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
        ),
      ),
      actions: _createActions(context),
    );
  }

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
  Widget _createNoDataWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(AppLocalizations.of(context)!.noData, softWrap: true),
          horizontalSpacer,
          TextButton.icon(
            onPressed: _reloadData,
            icon: const Icon(Symbols.refresh),
            label: Text(AppLocalizations.of(context)!.reload),
          ),
        ],
      ),
    );
  }

  /// Creates the list header widget with filter and remove action buttons.
  Widget _createListHeaderWidget() {
    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        // Filter input.
        Expanded(
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.filter,
                  suffixIcon: widget.initialExcluded == null
                      ? const Icon(Symbols.filter_list_alt)
                      : IconButton(
                          isSelected: _excluded,
                          icon: const Icon(Symbols.filter_list_alt),
                          selectedIcon: Icon(
                            Symbols.filter_alt_off,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          tooltip: AppLocalizations.of(
                            context,
                          )!.excludeSelectionDescription,
                          onPressed: () =>
                              setState(() => _excluded = !_excluded),
                        ),
                ),
                onChanged: (String filterText) {
                  setState(() {
                    _filter = filterText;
                  });

                  _reloadData();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Creates the list view widget.
  Widget _createListViewWidget() {
    return ListView.separated(
      separatorBuilder: (context, index) {
        return const Divider(height: 1);
      },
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

    final isOnlyInitial =
        widget.threeState &&
        _initialSelectedValues.contains(item.getIdentifier()) &&
        !_selectedValues.contains(item.getIdentifier());
    var leadingTile = Checkbox(
      onChanged: (_) {
        _onItemChecked(index);
      },
      value: _selectedValues.contains(item.getIdentifier()) || isOnlyInitial,
      activeColor: isOnlyInitial
          ? Theme.of(context).colorScheme.onSurfaceVariant
          : null,
    );

    return ListTile(
      leading: leadingTile,
      minVerticalPadding: 0,
      visualDensity: const VisualDensity(vertical: 0),
      title: Text(item.getDisplayDescription()),
      onTap: () {
        _onItemChecked(index);
      },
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
              width: 200,
              height: 15,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface,
                borderRadius: BorderRadius.circular(5),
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
    var result = widget.threeState
        ? [_initialSelectedValues, _selectedValues]
        : widget.initialExcluded != null
        ? (_selectedValues, _excluded)
        : _selectedValues;
    return [
      TextButton(
        onPressed: () => Navigator.pop(context, null),
        child: Text(locales.cancel),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, result),
        child: Text(locales.save),
      ),
    ];
  }
}

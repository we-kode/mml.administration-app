import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/chip_choices.dart';
import 'package:mml_admin/components/expandable_fab.dart';
import 'package:mml_admin/components/horizontal_spacer.dart';
import 'package:mml_admin/components/lazy_list_loader.dart';
import 'package:mml_admin/components/list_subfilter_view.dart';
import 'package:mml_admin/components/measure_size.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/components/sliver_offset_list.dart';
import 'package:mml_admin/components/storage_warning_banner.dart';
import 'package:mml_admin/components/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/model_base.dart';
import 'package:mml_admin/models/model_list.dart';
import 'package:mml_admin/models/navigation_state.dart';
import 'package:mml_admin/models/subfilter.dart';
import 'package:mml_admin/services/router.dart';
import 'package:shimmer/shimmer.dart';

/// Function to load data with the passed [filter], starting from [offset] and
/// loading an amount of [take] data. Also a [subfilter] can be added to filter the list more specific.
typedef LoadDataFunction =
    Future<ModelList> Function({
      String? filter,
      int? offset,
      int? take,
      Subfilter? subfilter,
    });

/// Function that deletes the items with the passed [itemIdentifiers].
///
/// This function should return a [Future], that either resolves with true
/// after successful deletion or false on cancel.
/// The list will reload the data starting from beginning, if true will be
/// returned.
typedef DeleteFunction = Future<bool> Function<T>(List<T> itemIdentifiers);

/// Function that is called when an action is performed on selected items the items with the passed [itemIdentifiers].
///
/// This function should return a [Future], that either resolves with true
/// after successful action or false on cancel.
/// The list will reload the data starting from beginning, if true will be
/// returned.
typedef ActionPerformedFunction =
    Future<bool> Function<T>(List<T> itemIdentifiers);

/// Function to be called when the back button is pressed. And the list should navigate up in folder structure.
typedef MoveUpFunction = Function(Subfilter? subFilter);

/// Function that updates the passed [item].
///
/// This function should return a [Future], that either resolves with true
/// after successful update or false on cancel.
/// The list will reload the data starting from beginning, if true will be
/// returned.
typedef EditFunction =
    Future<bool> Function(ModelBase item, Subfilter? subFilter);

/// Function that creates an new item.
///
/// This function should return a [Future], that either resolves with true
/// after successful creation or false on cancel.
/// The list will reload the data starting from beginning, if true will be
/// returned.
typedef AddFunction = Future<bool> Function();

/// Function called if selectable tags of [item] changed.
typedef AvailableTagsChangedFunction =
    void Function(ModelBase item, List<ModelBase> changedTags);

/// Function that returns whether the tags of [item] can be changed.
typedef TagsEditableFunction = bool Function(ModelBase item);

/// List that supports async loading of data, when necessary in chunks.
class AsyncListView extends StatefulWidget {
  /// Function to load data with the passed [filter], starting from [offset] and
  /// loading an amount of [take] data.
  final LoadDataFunction loadData;

  /// Function that deletes the items with the passed [itemIdentifiers].
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful deletion or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned. Null hides the delete action.
  final DeleteFunction? deleteItems;

  /// Function that assigns the items with the passed [itemIdentifiers].
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful deletion or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned.
  final ActionPerformedFunction? assignItems;

  /// Function that locks the items with the passed [itemIdentifiers].
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful operation or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned.
  final ActionPerformedFunction? lockItems;

  /// Function that synchronizes the items with the passed [itemIdentifiers]
  /// with partner instances.
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful operation or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned.
  final ActionPerformedFunction? syncItems;

  /// Function that revokes the synchronization of the items with the passed
  /// [itemIdentifiers] with partner instances.
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful operation or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned.
  final ActionPerformedFunction? revokeSyncItems;

  /// Function that creates a share link for the items with the passed
  /// [itemIdentifiers].
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful operation or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned.
  final ActionPerformedFunction? shareItems;

  /// Function that transcribes the items with the passed [itemIdentifiers]
  /// again with the AI processing.
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful operation or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned.
  final ActionPerformedFunction? transcribeItems;

  /// Indicates, whether the add button should be shown or not.
  final bool showAddButton;

  /// Function that creates an new item.
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful creation or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned.
  final AddFunction? addItem;

  /// Function that updates the passed [item].
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful update or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned. Null disables opening the items.
  final EditFunction? editItem;

  /// Subaction buttons which can be used to add multiple sub actions to the main add button
  final List<ActionButton>? subactions;

  /// A subfilter widget which can be used to add subfilters like chips for more filter possibilities.
  final ListSubfilterView? subfilter;

  /// Navigation state if a hierarchical view is used.
  final NavigationState? navState;

  /// Function to be called when the back button is pressed. And the list should navigate up in folder structure.
  final MoveUpFunction? moveUp;

  /// Function to load all available tags which can be selected in list group view.
  /// If group tags in list exists this function should not be null.
  final ModelList? availableTags;

  /// Function called if selectable tags of [item] changed. If tags in [item] exists this function should not be null.
  final AvailableTagsChangedFunction? onChangedAvailableTags;

  /// Function that returns whether the tags of an item can be changed with the
  /// fast actions. Null allows it for all items.
  final TagsEditableFunction? canEditTags;

  /// Indicates whether to enable fast action switch in header or not.
  final bool enableFastActionSwitch;

  /// Buttons shown next to the filter input.
  final List<Widget>? actions;

  /// Notifies when the data changed on the server. The list is reloaded
  /// without a loading indicator.
  final Listenable? refresh;

  /// Initializes the list view.
  const AsyncListView({
    super.key,
    required this.loadData,
    required this.deleteItems,
    required this.editItem,
    this.assignItems,
    this.lockItems,
    this.syncItems,
    this.revokeSyncItems,
    this.shareItems,
    this.transcribeItems,
    this.addItem,
    this.showAddButton = true,
    this.subactions,
    this.subfilter,
    this.navState,
    this.moveUp,
    this.availableTags,
    this.onChangedAvailableTags,
    this.canEditTags,
    this.enableFastActionSwitch = false,
    this.actions,
    this.refresh,
  });

  @override
  State<AsyncListView> createState() => _AsyncListViewState();
}

/// State of the list view.
class _AsyncListViewState extends State<AsyncListView> {
  final RouterService _routerService = RouterService.getInstance();

  /// Indicates, whether the list is currently in multi select mode.
  bool _isInMultiSelectMode = false;

  /// Identifiers of the selected items in the list.
  List<dynamic> _selectedItems = [];

  /// Loader of the lazy loaded items.
  late final LazyListLoader _loader = LazyListLoader(
    load: (offset, take) => widget.loadData(
      filter: _filter,
      offset: offset,
      take: take,
      subfilter: widget.subfilter?.filter,
    ),
    onChanged: _onItemsChanged,
  );

  /// Controller of the list, used to keep the visible items in place.
  final ScrollController _scrollController = ScrollController();

  /// Fixed height of one row and of one group header.
  double? _rowExtent;
  double? _headerExtent;

  /// Height of the tags of one row, which is the same for all rows.
  double? _tagsExtent;

  /// Indicates, whether loaded rows, that were not measured yet, must be
  /// measured.
  bool _needsMeasure = true;

  /// Indicates, whether the next measurement replaces the row height instead
  /// of growing it.
  bool _remeasure = true;

  /// Items, whose rows were measured.
  Expando<bool> _measured = Expando();

  /// Indices of the items measured in the current frame.
  List<int> _measuring = [];

  /// Cached groups of the items.
  Expando<String> _groups = Expando();

  /// Start of every row followed by the end of the last row, recomputed
  /// whenever the items or heights change.
  List<double> _offsets = [];

  /// Filter to send to the sever.
  String? _filter;

  /// Controller of the input of the [_filter].
  final TextEditingController _filterController = TextEditingController();

  /// Indicates whether fast actions are enabled in list items or not.
  bool fastActionsEnabled = false;

  @override
  void initState() {
    _reloadData();
    if (widget.subfilter != null) {
      widget.subfilter!.filter.addListener(_reloadData);
    }
    widget.refresh?.addListener(_refreshData);
    if (widget.navState != null) {
      widget.navState!.addListener(_handleNavState);
    }
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    widget.subfilter?.filter.removeListener(_reloadData);
    widget.refresh?.removeListener(_refreshData);
    widget.navState?.removeListener(_handleNavState);
    _filterController.dispose();
    _scrollController.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Measures the rows again, when the text size changes.
    MediaQuery.textScalerOf(context);
    _needsMeasure = true;
    _remeasure = true;
    _tagsExtent = null;
    _measured = Expando();
    _groups = Expando();
  }

  /// Lazy loaded items.
  ModelList? get _items => _loader.items;

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      autofocus: true,
      focusNode: FocusNode(),
      onKeyEvent: (event) => {
        if (event.logicalKey == LogicalKeyboardKey.f5) {_reloadData()},
      },
      child: Scaffold(
        body: Column(
          children: [
            // List header with filter and action buttons.
            _createListHeaderWidget(),
            const StorageWarningBanner(),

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

        // Floating button.
        floatingActionButton: _createActionButton(),
      ),
    );
  }

  /// Called when hierarchical view in list is used and the back button is pressed or some changes in navigation took place.
  void _handleNavState() {
    if (!widget.navState!.returnClicked) {
      return;
    }

    if (widget.navState!.returnClicked) {
      widget.navState!.returnReleased();
      widget.moveUp != null ? widget.moveUp!(widget.subfilter?.filter) : null;
    }
  }

  /// Stores the identifier of the item at the [index] or removes it, when
  /// the identifier was in the list of selected items.
  void _onItemChecked(int index) {
    if (_selectedItems.any(
      (item) => item.getIdentifier() == _items![index]?.getIdentifier(),
    )) {
      _selectedItems.remove(_items![index]);
    } else if (_items![index] != null) {
      _selectedItems.add(_items![index]!);
    }

    setState(() {
      _selectedItems = _selectedItems;
    });
  }

  /// Reloads the data starting from the beginning.
  void _reloadData() {
    if (!mounted) {
      return;
    }

    _loader.reload();
  }

  /// Reloads the data and keeps the shown items until it is loaded.
  void _refreshData() {
    if (!mounted || _isInMultiSelectMode) {
      return;
    }

    _loader.reload(quiet: true);
  }

  /// Applies a change of the loaded items and keeps the visible items in
  /// place.
  void _onItemsChanged(VoidCallback apply) {
    if (!mounted) {
      return;
    }

    final anchor = _scrollAnchor();
    setState(() {
      apply();
      _needsMeasure = true;
      if (_loader.isLoading) {
        _rowExtent = null;
        _tagsExtent = null;
        _remeasure = true;
        _measured = Expando();
      }
      _computeOffsets();
    });
    _restoreScrollAnchor(anchor);
  }

  /// Show a floating action button or an expanding fab.
  ///
  /// When no sub action buttons given, only the add action button is shown, when [widget.showAddButton] is true.
  /// When a list of sub action buttons is provided, an expandable action button will be shown.
  Widget _createActionButton() {
    return Visibility(
      visible: widget.showAddButton,
      child: widget.subactions != null && widget.subactions!.isNotEmpty
          ? ExpandableFab(
              distance: 96.0,
              children: [
                for (final action in widget.subactions!)
                  ActionButton(
                    icon: action.icon,
                    onPressed: action.onPressed == null
                        ? null
                        : () async {
                            final reload = await action.onPressed!();
                            if (reload) {
                              _reloadData();
                            }
                            return reload;
                          },
                  ),
              ],
            )
          : FloatingActionButton(
              onPressed: () {
                if (widget.addItem == null) {
                  return;
                }

                widget.addItem!().then((value) {
                  if (value) {
                    _reloadData();
                  }
                });
              },
              tooltip: AppLocalizations.of(context)!.add,
              child: const Icon(Symbols.add),
            ),
    );
  }

  /// Creates the list header widget with filter and remove action buttons.
  Widget _createListHeaderWidget() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          // Filter input.
          Visibility(
            visible: !_isInMultiSelectMode,
            child: Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      if (widget.navState != null)
                        IconButton(
                          onPressed: widget.navState!.path != null
                              ? () => widget.navState!.returnPressed()
                              : null,
                          icon: const Icon(Symbols.arrow_back),
                        ),
                      IconButton(
                        onPressed: () => _reloadData(),
                        icon: const Icon(Symbols.refresh),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _filterController,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.of(context)!.filter,
                            icon: const Icon(Symbols.filter_list_alt),
                          ),
                          onChanged: (String filterText) {
                            setState(() {
                              _filter = filterText;
                            });

                            _reloadData();
                          },
                        ),
                      ),
                      widget.enableFastActionSwitch
                          ? IconButton(
                              onPressed: () => setState(() {
                                fastActionsEnabled = !fastActionsEnabled;
                              }),
                              icon: Icon(
                                fastActionsEnabled
                                    ? Symbols.edit_off
                                    : Symbols.edit,
                              ),
                            )
                          : const SizedBox.shrink(),
                      ...?widget.actions,
                    ],
                  ),
                  // add subfilter if one is provided.
                  verticalSpacer,
                  if (widget.subfilter != null) widget.subfilter!,
                  if (widget.navState?.path != null)
                    Chip(
                      side: BorderSide.none,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.secondaryContainer,
                      labelStyle: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSecondaryContainer,
                      ),
                      label: Text(widget.navState!.path!),
                    ),
                ],
              ),
            ),
          ),

          // Remove action buttons. Only visible in multi select mode.
          Visibility(
            visible: _isInMultiSelectMode,
            child: Expanded(
              child: Container(
                padding: const EdgeInsets.only(top: 5, bottom: 5),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _isInMultiSelectMode = false;
                          _selectedItems = [];
                        });
                      },
                      icon: const Icon(Symbols.close),
                      tooltip: AppLocalizations.of(context)!.cancel,
                    ),
                    horizontalSpacer,
                    Text("${_selectedItems.length}"),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        for (var element in _items!.whereType<ModelBase>()) {
                          if (!_selectedItems.contains(element)) {
                            _selectedItems.add(element);
                          }
                        }

                        setState(() {
                          _selectedItems = _selectedItems;
                        });
                      },
                      icon: const Icon(Symbols.check_box),
                      tooltip: AppLocalizations.of(context)!.selectLoaded,
                    ),
                    if (widget.shareItems != null)
                      _createSelectionAction(
                        widget.shareItems!,
                        Symbols.share,
                        AppLocalizations.of(context)!.share,
                      ),
                    if (widget.syncItems != null)
                      _createSelectionAction(
                        widget.syncItems!,
                        Symbols.sync,
                        AppLocalizations.of(context)!.synchronize,
                      ),
                    if (widget.revokeSyncItems != null)
                      _createSelectionAction(
                        widget.revokeSyncItems!,
                        Symbols.sync_disabled,
                        AppLocalizations.of(context)!.revokeSync,
                      ),
                    if (widget.transcribeItems != null)
                      _createSelectionAction(
                        widget.transcribeItems!,
                        Symbols.lyrics,
                        AppLocalizations.of(context)!.transcribe,
                      ),
                    if (widget.lockItems != null)
                      _createSelectionAction(
                        widget.lockItems!,
                        Symbols.lock_outline,
                        AppLocalizations.of(context)!.lock,
                      ),
                    if (widget.assignItems != null)
                      _createSelectionAction(
                        widget.assignItems!,
                        Symbols.assignment_add,
                        AppLocalizations.of(context)!.assignTo,
                      ),
                    if (widget.deleteItems != null)
                      IconButton(
                        onPressed: () {
                          showProgressIndicator();
                          widget.deleteItems!(_selectedItems)
                              .then((value) {
                                if (!mounted) {
                                  return;
                                }

                                _routerService.navigatorKey.currentState!.pop();

                                if (!value) {
                                  return;
                                }

                                setState(() {
                                  _isInMultiSelectMode = false;
                                  _selectedItems = [];
                                });

                                _reloadData();
                              })
                              .onError((error, stackTrace) {
                                if (!mounted) {
                                  return;
                                }

                                _routerService.navigatorKey.currentState!.pop();
                              });
                        },
                        icon: const Icon(Symbols.delete),
                        tooltip: AppLocalizations.of(context)!.remove,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Creates a button performing the [action] on the selected items.
  Widget _createSelectionAction(
    ActionPerformedFunction action,
    IconData icon,
    String tooltip,
  ) {
    return IconButton(
      onPressed: () {
        showProgressIndicator();
        action(_selectedItems)
            .then((value) {
              if (!mounted) {
                return;
              }

              _routerService.navigatorKey.currentState!.pop();

              if (!value) {
                return;
              }

              setState(() {
                _isInMultiSelectMode = false;
                _selectedItems = [];
              });

              _reloadData();
            })
            .onError((error, stackTrace) {
              if (!mounted) {
                return;
              }

              _routerService.navigatorKey.currentState!.pop();
            });
      },
      icon: Icon(icon),
      tooltip: tooltip,
    );
  }

  /// Creates the list view widget.
  Widget _createListViewWidget() {
    return Stack(
      children: [
        _rowExtent == null
            ? _createLoadingWidget()
            : CustomScrollView(
                controller: _scrollController,
                slivers: [
                  SliverOffsetList(
                    offsets: _offsets,
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _createRow(index),
                      childCount: _items!.length,
                    ),
                  ),
                ],
              ),
        if (_needsMeasure) _createMeasureWidget(),
      ],
    );
  }

  /// Creates the offstage widget measuring the loaded rows, that were not
  /// measured yet, a loading row and a group header. The tags are measured
  /// once before, because building them for all rows blocks the app.
  Widget _createMeasureWidget() {
    final items = _items!;
    _measuring = [];
    for (var i = 0; i < items.length && _measuring.length < 150; i++) {
      if (items[i] != null && _measured[items[i]!] == null) {
        _measuring.add(i);
      }
    }

    if (_tagsExtent == null) {
      for (final i in _measuring) {
        if (_getGroupTags(items[i]!) case var tags?) {
          return Offstage(
            child: MeasureSize(onHeight: _onTagsMeasured, child: tags),
          );
        }
      }
    }

    return Offstage(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_measuring.isNotEmpty)
            MeasureSize(
              onHeight: (height) => _headerExtent = height,
              child: _groupHeader(items[_measuring.first]!, '-'),
            ),
          MeasureSize(
            onHeight: _onRowsMeasured,
            child: Stack(
              children: [
                _createLoadingTile(),
                for (final i in _measuring)
                  _createListTile(i, isMeasured: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Takes over the measured [height] of the tags, so the rows are measured
  /// next.
  void _onTagsMeasured(double height) {
    if (mounted && _tagsExtent == null) {
      setState(() => _tagsExtent = height);
    }
  }

  /// Takes over the measured [height] of the rows. The row height only grows,
  /// unless all rows are measured again.
  void _onRowsMeasured(double height) {
    if (!mounted || !_needsMeasure) {
      return;
    }

    final anchor = _scrollAnchor();
    setState(() {
      for (final i in _measuring) {
        final item = _items![i];
        if (item != null) {
          _measured[item] = true;
        }
      }
      _needsMeasure = _measuring.length == 150;
      _rowExtent = _remeasure || _rowExtent == null
          ? height + 1
          : max(_rowExtent!, height + 1);
      _remeasure = false;
      _computeOffsets();
    });
    _restoreScrollAnchor(anchor);
  }

  /// Returns the group of the [item].
  String _groupOf(ModelBase item) =>
      _groups[item] ??= item.getGroup(context) ?? '';

  /// Indicates whether a group header is shown above the item at [index].
  bool _hasHeader(int index) {
    final item = _items![index];
    if (item == null || (widget.subfilter?.filter.isGrouped ?? false)) {
      return false;
    }

    final group = _groupOf(item);
    final previous = index == 0 ? null : _items![index - 1];
    return group.isNotEmpty &&
        (index == 0 || (previous != null && _groupOf(previous) != group));
  }

  /// Computes the layout offsets of all rows.
  void _computeOffsets() {
    final items = _items;
    if (items == null || _rowExtent == null) {
      _offsets = [];
      return;
    }

    _offsets = List.filled(items.length + 1, 0);
    for (var index = 0; index < items.length; index++) {
      _offsets[index + 1] = _offsets[index] + _extent(index);
    }
  }

  /// Returns the height of the row at [index].
  double _extent(int index) =>
      _rowExtent! + (_hasHeader(index) ? _headerExtent ?? 0 : 0);

  /// Returns the index of the first visible row and the scrolled distance
  /// into it.
  (int, double)? _scrollAnchor() {
    if (!_scrollController.hasClients) {
      return null;
    }

    final pixels = _scrollController.position.pixels;
    for (var index = 0; index + 1 < _offsets.length; index++) {
      if (pixels < _offsets[index + 1]) {
        return (index, pixels - _offsets[index]);
      }
    }

    return null;
  }

  /// Corrects the scroll position, so that the row of the [anchor] stays in
  /// place.
  void _restoreScrollAnchor((int, double)? anchor) {
    if (anchor == null || _loader.isLoading || !_scrollController.hasClients) {
      return;
    }

    final (index, within) = anchor;
    if (_offsets.isEmpty) {
      return;
    }

    final pixels = _offsets[min(index, _offsets.length - 1)] + within;

    final position = _scrollController.position;
    if (pixels != position.pixels) {
      position.correctPixels(pixels);
    }
  }

  /// Creates the row at [index] with an optional group header and a divider.
  Widget _createRow(int index) {
    final isPreviousLoaded = index == 0 || _items![index - 1] != null;
    if (!isPreviousLoaded) {
      _loader.request(index - 1);
    }
    _loader.request(index);

    final item = _items![index];
    return Column(
      children: [
        if (_hasHeader(index))
          SizedBox(
            height: _headerExtent,
            child: _groupHeader(item!, _groupOf(item)),
          ),
        Expanded(
          child: ClipRect(
            child: OverflowBox(
              minHeight: 0,
              maxHeight: double.infinity,
              child: item == null || !isPreviousLoaded
                  ? _createLoadingTile()
                  : _createListTile(index),
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  /// Creates a loading indicator widget.
  Widget _createLoadingWidget() {
    return const Center(child: CircularProgressIndicator());
  }

  /// Creates a widget that will be shown, if no data were loaded or an error
  /// occurred during loading of data.
  Widget _createNoDataWidget() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(AppLocalizations.of(context)!.noData),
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

  /// Creates a tile widget for one list item at the given [index]. Content of
  /// known size is left out, if the tile [isMeasured] only.
  Widget _createListTile(int index, {bool isMeasured = false}) {
    var item = _items![index];

    if (item == null) {
      return _createLoadingTile();
    }

    var leadingTile = item.getAvatar(context) == null
        ? !_isInMultiSelectMode
              ? item.getPrefixIcon(context)
              : _selectCheckbox(index, item)
        : Column(
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(10.0)),
                    child: Container(
                      height: 42,
                      width: 42,
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      child: isMeasured ? null : item.getAvatar(context),
                    ),
                  ),
                  if (item.getSecureState(context) != null)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: item.getSecureState(context)!,
                    ),
                  if (_isInMultiSelectMode)
                    Positioned(
                      bottom: -6,
                      right: -6,
                      child: _selectCheckbox(index, item),
                    ),
                ],
              ),
              if (item.getDisplayDescriptionSuffix(context) != null)
                SizedBox(
                  width: 56,
                  child: SingleChildScrollView(
                    child: Center(
                      child: Text(
                        "${item.getDisplayDescriptionSuffix(context)}",
                        softWrap: false,
                        textScaler: const TextScaler.linear(0.8),
                      ),
                    ),
                  ),
                ),
            ],
          );

    return _listTile(
      leadingTile,
      item,
      index,
      isMeasured && item.getTags() != null
          ? SizedBox(height: _tagsExtent)
          : _getGroupTags(item),
    );
  }

  /// Creates the group header showing the [group] of the [item].
  Widget _groupHeader(ModelBase item, String group) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
      child: _groupChip(item, group),
    );
  }

  Widget _groupChip(ModelBase item, String group) {
    final colors = Theme.of(context).colorScheme;
    final filter = widget.subfilter == null || _isInMultiSelectMode
        ? null
        : item.getGroupFilter();

    return filter == null
        ? Chip(
            side: BorderSide.none,
            backgroundColor: colors.secondaryContainer,
            labelStyle: TextStyle(color: colors.onSecondaryContainer),
            label: Text(group),
          )
        : ActionChip(
            mouseCursor: SystemMouseCursors.click,
            side: BorderSide.none,
            backgroundColor: colors.secondaryContainer,
            labelStyle: TextStyle(color: colors.onSecondaryContainer),
            label: Text(group),
            onPressed: () => _selectGroup(filter),
          );
  }

  void _selectGroup(Subfilter filter) {
    _filterController.clear();
    _filter = null;
    widget.subfilter!.filter.replaceWith(filter);
  }

  /// Creates a tile widget for one list [item] with its [tags] at the given
  /// [index].
  ListTile _listTile(
    Widget? leadingTile,
    ModelBase item,
    int index,
    Widget? tags,
  ) {
    final trailingSubStyle = Theme.of(context).textTheme.bodyMedium;
    return ListTile(
      leading: leadingTile,
      minVerticalPadding: 5,
      visualDensity: const VisualDensity(vertical: 0),
      isThreeLine: item.getTags() != null || item.getSubtitle(context) != null,
      title: Wrap(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              item.getDisplayDescription(),
              overflow: TextOverflow.fade,
              maxLines: 1,
              softWrap: false,
            ),
          ),
        ],
      ),
      subtitle: (item.getTags() != null || item.getSubtitle(context) != null)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.getSubtitleWidget(context) case var subtitle?)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: subtitle,
                  )
                else if (item.getSubtitle(context) != null)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(top: 2),
                    child: Text.rich(
                      TextSpan(
                        text: item.getSubtitle(context)!,
                        children: [
                          if (item.getSubtitleNote(context) != null)
                            TextSpan(
                              text: ' · ${item.getSubtitleNote(context)}',
                              style: const TextStyle(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ],
                      ),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ?tags,
              ],
            )
          : null,
      trailing:
          (item.getMetadata(context) != null ||
              item.getSubMetadata(context) != null ||
              item.getMetadataWidget(context) != null ||
              item.getSubMetadataWidget(context) != null)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                item.getMetadataWidget(context) ??
                    (item.getMetadata(context) != null
                        ? Text(
                            item.getMetadata(context)!,
                            style: Theme.of(context).textTheme.titleMedium,
                          )
                        : const SizedBox.shrink()),
                item.getSubMetadataWidget(context) ??
                    (item.getSubMetadata(context) != null
                        ? Text(
                            item.getSubMetadata(context)!,
                            style: trailingSubStyle!.copyWith(
                              color: Theme.of(
                                context,
                              ).textTheme.bodySmall!.color,
                            ),
                          )
                        : const SizedBox.shrink()),
              ],
            )
          : null,
      onTap: () {
        if (!item.isDeletable && _isInMultiSelectMode) {
          return;
        }

        if (_isInMultiSelectMode) {
          _onItemChecked(index);
        } else {
          widget.editItem?.call(item, widget.subfilter?.filter).then((value) {
            if (value) {
              _reloadData();
            }
          });
        }
      },
      onLongPress: () {
        if (!item.isDeletable) {
          return;
        }

        if (!_isInMultiSelectMode) {
          setState(() {
            _isInMultiSelectMode = true;
          });
        }

        _onItemChecked(index);
      },
    );
  }

  /// Creates Tags in the list if some tags exists.
  Widget? _getGroupTags(ModelBase item) {
    return item.getTags() != null
        ? Padding(
            padding: const EdgeInsets.only(top: 2, right: 5),
            child: ChipChoices(
              selectableItems: widget.availableTags!,
              initialSelectedItems: item.getTags()!,
              onSelectionChanged: (selectedItems) =>
                  widget.onChangedAvailableTags!(item, selectedItems),
              isEditable:
                  fastActionsEnabled &&
                  (widget.canEditTags?.call(item) ?? true),
            ),
          )
        : null;
  }

  Widget _selectCheckbox(int index, ModelBase item) {
    return Checkbox(
      splashRadius: 0,
      side: BorderSide.none,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(5.0)),
      ),
      onChanged: (_) {
        _onItemChecked(index);
      },
      value: _selectedItems.any(
        (elem) => elem.getIdentifier() == item.getIdentifier(),
      ),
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
}

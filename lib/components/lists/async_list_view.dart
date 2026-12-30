import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/mouse_drag_scroll.dart';
import 'package:mml_admin/components/lists/delete_selected_button.dart';
import 'package:mml_admin/components/lists/item_action.dart';
import 'package:mml_admin/components/lists/list_group_header.dart';
import 'package:mml_admin/components/lists/list_message.dart';
import 'package:mml_admin/components/lists/list_selection_bar.dart';
import 'package:mml_admin/theme/wkd_state.dart';
import 'package:mml_admin/components/filter/wkd_search_bar.dart';
import 'package:mml_admin/components/common/expandable_fab.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/components/lists/lazy_list_loader.dart';
import 'package:mml_admin/components/lists/list_subfilter_view.dart';
import 'package:mml_admin/components/lists/selected_row.dart';
import 'package:mml_admin/components/filter/tag_chip.dart';
import 'package:mml_admin/components/common/measure_size.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/components/lists/sliver_offset_list.dart';
import 'package:mml_admin/components/lists/undeletable_hint.dart';
import 'package:mml_admin/components/backup/backup_warning_banner.dart';
import 'package:mml_admin/components/common/storage_warning_banner.dart';
import 'package:mml_admin/components/common/vertical_spacer.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/common/navigation_state.dart';
import 'package:mml_admin/models/common/subfilter.dart';
import 'package:mml_admin/view_models/main/page_header.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mml_admin/models/common/shortcut_keys.dart';
import 'package:mml_admin/theme/wkd_size.dart';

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

/// Function to be called when the back button is pressed. And the list should navigate up in folder structure.
typedef MoveUpFunction = Function(Subfilter? subFilter);

/// Function that updates the passed [item].
///
/// This function should return a [Future], that either resolves with true
/// after successful update or false on cancel.
/// The list will reload the data starting from beginning, if true will be
/// returned.
typedef EditFunction =
    Future<bool?> Function(ModelBase item, Subfilter? subFilter);

/// Function that creates an new item.
///
/// This function should return a [Future], that either resolves with true
/// after successful creation or false on cancel.
/// The list will reload the data starting from beginning, if true will be
/// returned.
typedef AddFunction = Future<bool?> Function();

/// Function called if selectable tags of [item] changed, which completes
/// when the change is saved.
typedef AvailableTagsChangedFunction =
    Future<void> Function(ModelBase item, List<ModelBase> changedTags);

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

  /// Actions on the selected items, offered in the selection bar and the
  /// context menu.
  final List<ItemAction> itemActions;

  /// Indicates, whether the add button should be shown or not.
  final bool showAddButton;

  /// Function that creates an new item.
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful creation or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned.
  final AddFunction? addItem;

  /// Set to add an item like the add button, as soon as the list shows; the
  /// list resets it.
  final ValueNotifier<bool>? addRequested;

  /// Function that updates the passed [item].
  ///
  /// This function should return a [Future], that either resolves with true
  /// after successful update or false on cancel.
  /// The list will reload the data starting from beginning, if true will be
  /// returned. Null disables opening the items.
  final EditFunction? editItem;

  /// Subaction buttons which can be used to add multiple sub actions to the main add button
  final List<ActionButton>? subactions;

  /// Name of the main action, which adds an item or runs the first sub
  /// action. The add label by default.
  final String? addLabel;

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

  /// Content shown in the page header in place of the title of the page.
  final Widget? heading;

  /// Whether [loadData] returns all items at once from the memory of the app
  /// and all rows have the same height. Then the shown rows stay until the
  /// new ones replace them, and only one row is measured.
  final bool isLocal;

  /// Text shown, while the list has no items.
  final String? emptyText;

  /// Called before the admin reloads the list, e.g. to read the data again.
  final Future<void> Function()? onReload;

  /// Notifies when the data changed on the server. The list is reloaded
  /// without a loading indicator.
  final Listenable? refresh;

  /// Returns the group of an item instead of [ModelBase.getGroup]. Groups of
  /// this function filter the list when clicked only with [groupFilterOf].
  final String? Function(ModelBase item)? groupOf;

  /// Returns the filter matching the group of an item, which is applied when
  /// the group header is clicked, or null, if the group cannot be filtered.
  final Subfilter? Function(ModelBase item)? groupFilterOf;

  /// Returns the lines of the header of a [group], the group alone if not
  /// set.
  final (String, String?) Function(ModelBase item, String group)? groupLinesOf;

  /// Identifies the grouping of [groupOf]; a change groups the items again.
  final Object? grouping;

  /// Builds a widget shown on top of the avatar of an item, e.g. to play it.
  final Widget Function(ModelBase item)? avatarOverlay;

  /// Initializes the list view.
  const AsyncListView({
    super.key,
    required this.loadData,
    required this.deleteItems,
    required this.editItem,
    this.itemActions = const [],
    this.addItem,
    this.addRequested,
    this.showAddButton = true,
    this.addLabel,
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
    this.heading,
    this.emptyText,
    this.isLocal = false,
    this.onReload,
    this.groupOf,
    this.groupFilterOf,
    this.groupLinesOf,
    this.grouping,
    this.avatarOverlay,
  });

  @override
  State<AsyncListView> createState() => _AsyncListViewState();
}

/// State of the list view.
class _AsyncListViewState extends State<AsyncListView> {
  /// Indicates, whether the list is currently in multi select mode.
  bool _isInMultiSelectMode = false;

  /// Identifiers of the selected items in the list.
  List<dynamic> _selectedItems = [];

  /// Filter view of the list. It is kept, when the page builds the list
  /// again with a new filter view of the same type, so the chosen filters
  /// stay in effect.
  late ListSubfilterView? _subfilter = widget.subfilter;

  /// Loader of the lazy loaded items.
  late final LazyListLoader _loader = LazyListLoader(
    load: (offset, take) => widget.loadData(
      filter: _filter,
      offset: offset,
      take: take,
      subfilter: _subfilter?.filter,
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

  /// Header of the page, which shows the search and the actions of the list,
  /// or null, if the list shows them itself.
  PageHeaderViewModel? _header;

  /// Whether the item of the open form is marked with the next loaded items.
  bool _marksOpenItem = true;

  /// Side pane of the main screen, which shows the opened item, or null.
  SidePaneController? _pane;

  @override
  void initState() {
    _reloadData();
    if (_subfilter != null) {
      _subfilter!.filter.addListener(_reloadData);
    }
    widget.refresh?.addListener(_refreshData);
    widget.addRequested?.addListener(_onAddRequested);
    _onAddRequested();
    if (widget.navState != null) {
      widget.navState!.addListener(_handleNavState);
    }
    super.initState();
  }

  @override
  void dispose() {
    _header?.hide(this);
    _pane?.removeListener(_onPaneChanged);
    _pane?.saves.removeListener(_refreshData);
    super.dispose();
    _subfilter?.filter.removeListener(_reloadData);
    widget.refresh?.removeListener(_refreshData);
    widget.addRequested?.removeListener(_onAddRequested);
    widget.navState?.removeListener(_handleNavState);
    _filterController.dispose();
    _scrollController.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _header = Provider.of<PageHeaderViewModel?>(context, listen: false);
    var pane = Provider.of<SidePaneController?>(context, listen: false);
    if (pane != _pane) {
      _pane?.removeListener(_onPaneChanged);
      _pane?.saves.removeListener(_refreshData);
      _pane = pane;
      _pane?.addListener(_onPaneChanged);
      _pane?.saves.addListener(_refreshData);
    }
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
    _header?.show(
      this,
      search: _isInMultiSelectMode ? null : _filterController,
      onSearch: _onFilterChanged,
      actions: _isInMultiSelectMode ? const [] : _createHeaderActions(),
      count: _items?.totalCount,
      heading: widget.heading,
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f5): _reload,
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _moveFocus(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _moveFocus(-1),
        const SingleActivator(LogicalKeyboardKey.enter): _openFocused,
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            setState(() => _focusIndex = null),
        for (var key in ShortcutKeys.deleteKeys)
          SingleActivator(key): _deleteFocused,
        if (widget.showAddButton)
          ShortcutKeys.activator(LogicalKeyboardKey.keyN): _addOrFirstSubaction,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Column(
            children: [
              // List header with filter and action buttons.
              _createListHeaderWidget(),
              const StorageWarningBanner(),
              const BackupWarningBanner(),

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
          floatingActionButton: _header == null ? _createActionButton() : null,
        ),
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
      widget.moveUp != null ? widget.moveUp!(_subfilter?.filter) : null;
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

  /// Reloads the data on request of the admin.
  Future<void> _reload() async {
    await widget.onReload?.call();
    if (mounted) {
      _reloadData();
    }
  }

  /// Reloads the data starting from the beginning.
  void _reloadData() {
    if (!mounted) {
      return;
    }

    _loader.reload(quiet: widget.isLocal);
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
      // The height of the rows of a local list is known after the first load.
      _needsMeasure = !widget.isLocal || _rowExtent == null || _remeasure;
      if (_loader.isLoading) {
        _rowExtent = null;
        _tagsExtent = null;
        _remeasure = true;
        _measured = Expando();
      }
      _computeOffsets();
    });
    _restoreScrollAnchor(anchor);
    if (!_marksOpenItem || _loader.isLoading) {
      return;
    }

    // A form can be opened together with the page, before its item is loaded.
    _marksOpenItem = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pane?.openId != null) {
        _onPaneChanged();
      }
    });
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
                  if (value ?? false) {
                    _reloadData();
                  }
                });
              },
              tooltip: AppLocalizations.of(context)!.add,
              child: const Icon(Symbols.add),
            ),
    );
  }

  /// Filters the list by the [text].
  void _onFilterChanged(String text) {
    setState(() {
      _filter = text;
    });

    _reloadData();
  }

  /// Creates the actions of the list: going up in the folders, reloading,
  /// switching the fast actions and the actions of the page.
  List<Widget> _createHeaderActions() {
    var locales = AppLocalizations.of(context)!;
    return [
      IconButton(
        onPressed: _reload,
        icon: const Icon(Symbols.refresh),
        tooltip: locales.reload,
      ),
      if (widget.enableFastActionSwitch &&
          !(_subfilter?.filter.isGrouped ?? false))
        IconButton(
          onPressed: () => setState(() {
            fastActionsEnabled = !fastActionsEnabled;
            _needsMeasure = true;
            _remeasure = true;
            _tagsExtent = null;
            _measured = Expando();
          }),
          isSelected: fastActionsEnabled,
          icon: const Icon(Symbols.edit),
          selectedIcon: const Icon(Symbols.edit_off),
          tooltip: locales.fastActions,
        ),
      ...?widget.actions,
      if (_header != null && widget.showAddButton) _primaryAction(),
    ];
  }

  /// Runs the sub [action] and reloads the list, if it asks for it.
  Future<void> _runSubaction(ActionButton action) async {
    if (await action.onPressed?.call() ?? false) {
      _reloadData();
    }
  }

  // a shortcut asked to add an item, which opens after the list showed
  void _onAddRequested() {
    final requested = widget.addRequested;
    if (requested == null || !requested.value) {
      return;
    }

    requested.value = false;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) {
          _add();
        }
      })
      ..scheduleFrame();
  }

  /// Adds an item and reloads the list, if one was added.
  Future<void> _add() async {
    if (await widget.addItem?.call() ?? false) {
      _reloadData();
    }
  }

  /// Creates the main action of the page in the page header: a filled button
  /// to add an item or, with sub actions, a split button running the first
  /// sub action with a menu of all sub actions.
  Widget _primaryAction() {
    var locales = AppLocalizations.of(context)!;
    var subactions = widget.subactions ?? const <ActionButton>[];
    var label = Text(widget.addLabel ?? locales.add);
    if (subactions.isEmpty) {
      return FilledButton.tonalIcon(
        onPressed: widget.addItem == null ? null : _add,
        icon: const Icon(Symbols.add),
        label: label,
      );
    }

    const full = Radius.circular(WkdShape.full);
    const inner = Radius.circular(WkdShape.extraSmall);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: WkdSpace.s1 / 2,
      children: [
        FilledButton.tonalIcon(
          style: FilledButton.styleFrom(
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.horizontal(left: full, right: inner),
            ),
          ),
          onPressed: subactions.first.onPressed == null
              ? null
              : () => _runSubaction(subactions.first),
          icon: subactions.first.icon,
          label: label,
        ),
        MenuAnchor(
          menuChildren: [
            for (var action in subactions)
              MenuItemButton(
                leadingIcon: action.icon,
                onPressed: action.onPressed == null
                    ? null
                    : () => _runSubaction(action),
                child: Text(action.label ?? ''),
              ),
          ],
          builder: (context, controller, _) => FilledButton.tonal(
            style: FilledButton.styleFrom(
              minimumSize: const Size(WkdSpace.s8, WkdSize.control),
              padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s2),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.horizontal(left: inner, right: full),
              ),
            ),
            onPressed: () =>
                controller.isOpen ? controller.close() : controller.open(),
            child: Tooltip(
              message: locales.moreActions,
              child: const Icon(Symbols.arrow_drop_down),
            ),
          ),
        ),
      ],
    );
  }

  /// Actions offered for the [items].
  List<ItemAction> _itemActions(Iterable<dynamic> items) => [
    for (var action in widget.itemActions)
      if (action.offeredFor == null ||
          items.whereType<ModelBase>().any(action.offeredFor!))
        action,
  ];

  /// Runs the [action] on the [items] and leaves the multi select mode and
  /// reloads the list, if the action asks for it.
  Future<void> _runAction(
    ActionPerformedFunction action,
    List<dynamic> items,
  ) => _afterChange(() => action(items), progress: false);

  /// Runs the [change] of the selected items and leaves the multi select mode
  /// and reloads the list, if it asks for it. With [progress] the progress
  /// shows meanwhile; actions, which open a form, show it themselves while
  /// they send their changes, so the form stays usable.
  Future<void> _afterChange(
    Future<bool> Function() change, {
    bool progress = true,
  }) async {
    bool changed;
    try {
      changed = await (progress ? withProgress(change) : change());
    } catch (_) {
      // Errors are shown by the api service.
      return;
    }

    if (!mounted || !changed) {
      return;
    }

    setState(() {
      _isInMultiSelectMode = false;
      _selectedItems = [];
    });
    _reloadData();
  }

  /// Creates the path of the shown folder with the button to go up, if the
  /// list shows a folder.
  Widget _folderPath() {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    return Row(
      children: [
        IconButton(
          onPressed: widget.navState!.returnPressed,
          icon: const Icon(Symbols.arrow_upward),
          tooltip: locales.folderUp,
        ),
        const SizedBox(width: WkdSpace.s1),
        Flexible(
          child: Text(
            widget.navState!.path!
                .split('-')
                .map((part) => part.trim())
                .join(' › '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
        ),
      ],
    );
  }

  /// Whether the list header has content, which is the selection or, while
  /// the page header shows the search, the subfilter and the folder path.
  bool get _hasListHeader =>
      _header == null ||
      _isInMultiSelectMode ||
      _subfilter != null ||
      widget.navState?.path != null;

  /// Creates the list header widget with filter and remove action buttons.
  Widget _createListHeaderWidget() {
    if (!_hasListHeader) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: WkdSpace.s1,
        horizontal: WkdSpace.s4,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          // Filter input.
          Visibility(
            visible: !_isInMultiSelectMode,
            child: Expanded(
              child: Column(
                children: [
                  if (_header == null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: WkdSearchBar(
                            controller: _filterController,
                            onChanged: _onFilterChanged,
                          ),
                        ),
                        ..._createHeaderActions(),
                      ],
                    ),
                    verticalSpacer,
                  ],
                  // add subfilter if one is provided.
                  ?_subfilter,
                  if (widget.navState?.path != null) _folderPath(),
                ],
              ),
            ),
          ),

          if (_isInMultiSelectMode) Expanded(child: _selectionBar()),
        ],
      ),
    );
  }

  /// Creates the bar of the multi select mode with the number of selected
  /// items and the actions on them.
  Widget _selectionBar() {
    return ListSelectionBar(
      count: _selectedItems.length,
      onCancel: () => setState(() {
        _isInMultiSelectMode = false;
        _selectedItems = [];
      }),
      onSelectLoaded: () => setState(() {
        for (var element in _items!.whereType<ModelBase>()) {
          if (!_selectedItems.contains(element)) {
            _selectedItems.add(element);
          }
        }
      }),
      actions: [
        if (_selectedItems.length == 1)
          for (var (icon, label, action)
              in (_selectedItems.single as ModelBase).getItemActions(context))
            IconButton(onPressed: action, icon: Icon(icon), tooltip: label),
        for (var action in _itemActions(_selectedItems))
          IconButton(
            onPressed: () => _runAction(action.run, _selectedItems),
            icon: Icon(action.icon),
            tooltip: action.label,
          ),
        if (widget.deleteItems != null)
          DeleteSelectedButton(
            undeletable: [
              for (var item in _selectedItems.whereType<ModelBase>())
                ?item.getUndeletableReason(context),
            ],
            onPressed: () => _deleteItems(_selectedItems),
          ),
      ],
    );
  }

  /// Deletes the [items] and leaves the multi select mode, if they were
  /// deleted.
  Future<void> _deleteItems(List<dynamic> items) =>
      _afterChange(() => widget.deleteItems!(items));

  /// Index of the row chosen with the arrow keys.
  int? _focusIndex;

  /// Moves the row chosen with the arrow keys by [delta] and scrolls it into
  /// view.
  void _moveFocus(int delta) {
    var count = _items?.length ?? 0;
    if (count == 0) {
      return;
    }

    var index = ((_focusIndex ?? (delta > 0 ? -1 : count)) + delta).clamp(
      0,
      count - 1,
    );
    setState(() => _focusIndex = index);
    _scrollTo(index);
  }

  /// Scrolls the row at the [index] into view.
  void _scrollTo(int index) {
    if (!_scrollController.hasClients || _offsets.length <= index + 1) {
      return;
    }

    var position = _scrollController.position;
    var top = _offsets[index];
    var bottom = _offsets[index + 1];
    if (top < position.pixels) {
      _scrollController.jumpTo(top);
    } else if (bottom > position.pixels + position.viewportDimension) {
      _scrollController.jumpTo(bottom - position.viewportDimension);
    }
  }

  /// Opens the row chosen with the arrow keys.
  void _openFocused() {
    var item = _focusIndex == null ? null : _items?[_focusIndex!];
    if (item != null && !_isInMultiSelectMode) {
      _openItem(item);
    }
  }

  /// Deletes the selected items or the row chosen with the arrow keys after
  /// asking.
  void _deleteFocused() {
    if (widget.deleteItems == null) {
      return;
    }

    if (_isInMultiSelectMode) {
      if (_selectedItems.isNotEmpty &&
          _selectedItems.whereType<ModelBase>().every(
            (item) => item.getUndeletableReason(context) == null,
          )) {
        _deleteItems(_selectedItems);
      }
      return;
    }

    var item = _focusIndex == null ? null : _items?[_focusIndex!];
    if (item != null && item.isDeletable) {
      _deleteItems([item]);
    }
  }

  /// Adds an item or runs the first sub action.
  void _addOrFirstSubaction() {
    var subactions = widget.subactions ?? const <ActionButton>[];
    if (subactions.isEmpty) {
      _add();
    } else if (subactions.first.onPressed != null) {
      _runSubaction(subactions.first);
    }
  }

  /// Marks the item, whose form the side pane shows, and scrolls it into
  /// view. The arrow keys go on from its row.
  void _onPaneChanged() {
    if (!mounted) {
      return;
    }

    var openId = _pane?.openId;
    var index = openId == null
        ? -1
        : _items?.indexWhere((item) => item?.getIdentifier() == openId) ?? -1;
    setState(() => _focusIndex = index < 0 ? null : index);
    if (index >= 0) {
      _scrollTo(index);
    }
  }

  /// Opens the item at the [index] for editing.
  void _openItem(ModelBase item) {
    var id = item.getIdentifier();
    if (_pane?.available ?? false) {
      _pane!.nextId = id;
    }
    widget.editItem?.call(item, _subfilter?.filter).then((value) {
      // The item was not shown in the side pane.
      if (_pane?.nextId == id) {
        _pane?.nextId = null;
      }
      if (mounted && !(_pane?.isOpen ?? false)) {
        setState(() => _focusIndex = null);
      }
      if (value ?? false) {
        _reloadData();
      }
    });
  }

  /// Adds a context menu to the [tile] of the item at the [index], which is
  /// opened with a secondary click.
  Widget _withContextMenu(int index, Widget tile) {
    return GestureDetector(
      onSecondaryTapUp: (details) =>
          _showContextMenu(index, details.globalPosition),
      child: tile,
    );
  }

  /// Shows the actions of the item at the [index] at the global [position]:
  /// opening, selecting, the actions on items and deleting it.
  Future<void> _showContextMenu(int index, Offset position) async {
    var item = _items![index];
    if (item == null || _isInMultiSelectMode) {
      return;
    }

    var locales = AppLocalizations.of(context)!;
    var overlay =
        Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
    var local = overlay.globalToLocal(position);
    var deletable = item.isDeletable && widget.deleteItems != null;
    var actions = item.isSelectable ? _itemActions([item]) : <ItemAction>[];
    var own = item.getItemActions(context);
    if (!_hasMenu(item)) {
      return;
    }

    var choice = await showMenu<int>(
      context: context,
      position: RelativeRect.fromRect(
        local & Size.zero,
        Offset.zero & overlay.size,
      ),
      items: [
        for (var (i, (icon, label, _)) in own.indexed)
          _menuItem(_ownActionOffset + i, icon, label),
        if (own.isNotEmpty && (widget.editItem != null || item.isSelectable))
          const PopupMenuDivider(),
        if (widget.editItem != null) _menuItem(-1, Symbols.edit, locales.edit),
        if (item.isSelectable) _menuItem(-2, Symbols.check_box, locales.select),
        if (actions.isNotEmpty) const PopupMenuDivider(),
        for (var (i, action) in actions.indexed)
          _menuItem(i, action.icon, action.label),
        if (deletable) ...[
          const PopupMenuDivider(),
          _menuItem(-3, Symbols.delete, locales.remove, destructive: true),
        ] else if (widget.deleteItems != null)
          if (item.getUndeletableReason(context) case var reason?) ...[
            const PopupMenuDivider(),
            PopupMenuItem<int>(
              enabled: false,
              child: UndeletableHint(reason: reason),
            ),
          ],
      ],
    );
    if (!mounted || choice == null) {
      return;
    }

    switch (choice) {
      case -1:
        _openItem(item);
      case -2:
        setState(() => _isInMultiSelectMode = true);
        _onItemChecked(index);
      case -3:
        _deleteItems([item]);
      case >= _ownActionOffset:
        own[choice - _ownActionOffset].$3();
      default:
        _runAction(actions[choice].run, [item]);
    }
  }

  /// Whether the context menu of the [item] offers anything.
  bool _hasMenu(ModelBase item) =>
      widget.editItem != null ||
      item.isSelectable ||
      item.getItemActions(context).isNotEmpty;

  PopupMenuItem<int> _menuItem(
    int value,
    IconData icon,
    String label, {
    bool destructive = false,
  }) {
    var color = destructive ? Theme.of(context).colorScheme.error : null;
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: WkdSpace.s3),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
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
    for (var i = 0; i < items.length && _measuring.length < _maxMeasured; i++) {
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
              child: _groupHeader(items[_measuring.first]!, '-', measure: true),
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

  /// Number of rows measured in one frame.
  int get _maxMeasured => widget.isLocal ? 1 : 150;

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
      _needsMeasure = !widget.isLocal && _measuring.length == _maxMeasured;
      _rowExtent = _remeasure || _rowExtent == null
          ? height + 1
          : max(_rowExtent!, height + 1);
      _remeasure = false;
      _computeOffsets();
    });
    _restoreScrollAnchor(anchor);
  }

  /// Returns the group of the [item].
  String _groupOf(ModelBase item) => _groups[item] ??=
      (widget.groupOf == null
          ? item.getGroup(context)
          : widget.groupOf!(item)) ??
      '';

  @override
  void didUpdateWidget(AsyncListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.subfilter?.runtimeType != _subfilter?.runtimeType) {
      _subfilter?.filter.removeListener(_reloadData);
      _subfilter = widget.subfilter;
      _subfilter?.filter.addListener(_reloadData);
      _reloadData();
    } else if (identical(widget.subfilter?.filter, _subfilter?.filter)) {
      // The same filter is shown with new values, e.g. a count.
      _subfilter = widget.subfilter;
    }
    if (oldWidget.refresh != widget.refresh) {
      oldWidget.refresh?.removeListener(_refreshData);
      widget.refresh?.addListener(_refreshData);
    }
    if (oldWidget.grouping != widget.grouping) {
      _groups = Expando();
      _computeOffsets();
    }
  }

  /// Indicates whether a group header is shown above the item at [index].
  bool _hasHeader(int index) {
    final item = _items![index];
    if (item == null || (_subfilter?.filter.isGrouped ?? false)) {
      return false;
    }

    final group = _groupOf(item);
    final previous = index == 0 ? null : _items![index - 1];
    return group.isNotEmpty &&
        (index == 0 || (previous != null && _groupOf(previous) != group));
  }

  /// Indicates whether the item at [index] belongs to a shown group, whose
  /// rows form one block.
  bool _inGroup(int index) {
    final item = _items![index];
    return item != null &&
        !(_subfilter?.filter.isGrouped ?? false) &&
        _groupOf(item).isNotEmpty;
  }

  /// Indicates whether the item at [index] is the last one of its group.
  bool _lastInGroup(int index) =>
      index + 1 >= _items!.length || _hasHeader(index + 1);

  /// Returns the height below the row at [index]: a divider between plain
  /// rows, a small gap between the rows of a group block.
  double _separator(int index) => !_inGroup(index)
      ? 1
      : _lastInGroup(index)
      ? WkdSpace.s1
      : WkdSpace.s1 / 2;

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
      _rowExtent! -
      1 +
      _separator(index) +
      (_hasHeader(index) ? _headerExtent ?? 0 : 0);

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
          child: _segment(
            index,
            OverflowBox(
              minHeight: 0,
              maxHeight: double.infinity,
              child: item == null || !isPreviousLoaded
                  ? _createLoadingTile()
                  : _withContextMenu(index, _createListTile(index)),
            ),
          ),
        ),
        if (_inGroup(index))
          SizedBox(height: _separator(index))
        else
          const Divider(height: 1),
      ],
    );
  }

  /// Puts the [tile] at [index] into the block of its group: rounded at the
  /// start and end of the group, tight between its rows.
  Widget _segment(int index, Widget tile) {
    if (!_inGroup(index)) {
      return ClipRect(child: tile);
    }

    Radius corner(bool outer) =>
        Radius.circular(outer ? WkdShape.medium : WkdShape.extraSmall);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s3),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: corner(_hasHeader(index)),
          bottom: corner(_lastInGroup(index)),
        ),
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          child: tile,
        ),
      ),
    );
  }

  /// Creates a loading indicator widget.
  Widget _createLoadingWidget() {
    return const Center(child: CircularProgressIndicator());
  }

  /// Creates a widget that will be shown, if no data were loaded or an error
  /// occurred during loading of data.
  Widget _createNoDataWidget() =>
      ListMessage(onReload: _reload, text: widget.emptyText);

  /// Creates a tile widget for one list item at the given [index]. Content of
  /// known size is left out, if the tile [isMeasured] only.
  Widget _createListTile(int index, {bool isMeasured = false}) {
    var item = _items![index];

    if (item == null) {
      return _createLoadingTile();
    }

    var prefix = item.getPrefixIcon(context);
    var leadingTile = item.getAvatar(context) == null
        ? !_isInMultiSelectMode
              // The icon is as high as an avatar, so it stays centered beside
              // title and subtitle, also above tags.
              ? prefix == null
                    ? null
                    : SizedBox(
                        height: _avatarSize,
                        child: Center(widthFactor: 1, child: prefix),
                      )
              : _selectCheckbox(index, item)
        : Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(WkdShape.extraSmall),
                ),
                child: Container(
                  height: _avatarSize,
                  width: _avatarSize,
                  color: item.framedAvatar
                      ? Theme.of(context).colorScheme.surfaceContainerHighest
                      : null,
                  child: isMeasured ? null : item.getAvatar(context),
                ),
              ),
              if (widget.avatarOverlay != null &&
                  !isMeasured &&
                  !_isInMultiSelectMode)
                Positioned.fill(child: widget.avatarOverlay!(item)),
              if (item.getSecureState(context) != null)
                Positioned(
                  top: WkdSpace.s1 / 2,
                  right: WkdSpace.s1 / 2,
                  child: item.getSecureState(context)!,
                ),
              if (_isInMultiSelectMode)
                Positioned(
                  bottom: -WkdSpace.s2,
                  right: -WkdSpace.s2,
                  child: _selectCheckbox(index, item),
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

  /// Creates the group header showing the [group] of the [item], which
  /// filters the list by the group, if the item offers a filter.
  Widget _groupHeader(ModelBase item, String group, {bool measure = false}) {
    final filter = _subfilter == null || _isInMultiSelectMode
        ? null
        : widget.groupFilterOf?.call(item) ??
              (widget.groupOf == null ? item.getGroupFilter() : null);
    final (label, detail) = widget.groupLinesOf == null
        ? (group, null)
        : measure
        ? (group, group)
        : widget.groupLinesOf!(item, group);
    return ListGroupHeader(
      label: label,
      detail: detail,
      onTap: filter == null ? null : () => _selectGroup(filter),
    );
  }

  void _selectGroup(Subfilter filter) {
    _filterController.clear();
    _filter = null;
    _subfilter!.filter.replaceWith(filter);
  }

  /// Creates a tile widget for one list [item] with its editable [tags] at
  /// the given [index]. Without editable tags, the assigned tags are shown
  /// compactly before the metadata.
  Widget _listTile(
    Widget? leadingTile,
    ModelBase item,
    int index,
    Widget? tags,
  ) {
    final theme = Theme.of(context);
    final selected = _isOpened(item);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: selected
          ? theme.colorScheme.onSecondaryContainer
          : theme.colorScheme.onSurfaceVariant,
    );
    final subtitleWidget = item.getSubtitleWidget(context);
    final subtitle = item.getSubtitle(context);
    final note = item.getSubtitleNote(context);
    final hasSubtitle = subtitleWidget != null || subtitle != null;
    final metadata =
        item.getMetadataWidget(context) ??
        (item.getMetadata(context) == null
            ? null
            : Text(
                item.getMetadata(context)!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ));
    final subMetadata =
        item.getSubMetadataWidget(context) ??
        (item.getSubMetadataSpan(context) == null
            ? null
            : Text.rich(item.getSubMetadataSpan(context)!, style: muted));
    final caption = item.getDisplayDescriptionSuffix(context);
    final leading = caption == null || leadingTile == null
        ? leadingTile
        // The list tile limits the height of the leading widget, so the
        // caption reaches into the space below, which the tags take.
        : SizedBox(
            width: _leadingWidth,
            height: _avatarSize,
            child: OverflowBox(
              maxHeight: double.infinity,
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: WkdSpace.s1,
                children: [
                  leadingTile,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(caption, maxLines: 1, style: muted),
                  ),
                ],
              ),
            ),
          );

    return SelectedRow(
      selected: selected,
      child: ListTile(
        tileColor: index == _focusIndex
            ? theme.colorScheme.onSurface.withValues(alpha: WkdState.focus)
            : null,
        selected: selected,
        leading: leading,
        isThreeLine: hasSubtitle && tags != null,
        title: Text(
          item.getDisplayDescription(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: hasSubtitle || tags != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ?subtitleWidget,
                  if (subtitleWidget == null && subtitle != null)
                    Text.rich(
                      TextSpan(
                        text: subtitle,
                        children: [
                          if (note != null)
                            TextSpan(
                              text: ' · $note',
                              style: const TextStyle(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ?tags,
                ],
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: WkdSpace.s3,
          children: [
            if (metadata != null || subMetadata != null)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                // Without metadata the sub metadata keeps its place in the
                // second line, like in the other lists.
                children: [
                  metadata ?? Text(' ', style: theme.textTheme.bodyMedium),
                  ?subMetadata,
                ],
              ),
            if (!_isInMultiSelectMode && _hasMenu(item))
              Builder(
                builder: (context) => IconButton(
                  onPressed: () {
                    var box = context.findRenderObject() as RenderBox;
                    _showContextMenu(
                      index,
                      box.localToGlobal(box.size.bottomLeft(Offset.zero)),
                    );
                  },
                  icon: const Icon(Symbols.more_vert),
                  tooltip: AppLocalizations.of(context)!.moreActions,
                ),
              ),
          ],
        ),
        onTap: widget.editItem == null && !_isInMultiSelectMode
            ? null
            : () {
                // The arrow keys go on from the clicked row.
                setState(() => _focusIndex = index);
                if (!item.isSelectable && _isInMultiSelectMode) {
                  return;
                }

                if (_isInMultiSelectMode) {
                  _onItemChecked(index);
                } else {
                  _openItem(item);
                }
              },
        onLongPress: () {
          if (!item.isSelectable) {
            return;
          }

          if (!_isInMultiSelectMode) {
            setState(() {
              _isInMultiSelectMode = true;
            });
          }

          _onItemChecked(index);
        },
      ),
    );
  }

  /// Tags of items, whose change is not saved yet, by their identifier.
  final Map<dynamic, List<ModelBase>> _unsavedTags = {};

  /// Last save of the tags of an item by its identifier. The saves of one
  /// item run one after another, so they do not overtake each other.
  final Map<dynamic, Future<void>> _tagSaves = {};

  /// Shows the changed [tags] of the [item] at once and saves them after
  /// the earlier changes of the item.
  void _changeTags(ModelBase item, List<ModelBase> tags) {
    final id = item.getIdentifier();
    setState(() => _unsavedTags[id] = tags);
    late final Future<void> save;
    save = (_tagSaves[id] ?? Future<void>.value())
        .then((_) => widget.onChangedAvailableTags!(item, tags))
        // The api service shows the error.
        .catchError((_) {})
        .whenComplete(() {
          if (_tagSaves[id] == save) {
            _tagSaves.remove(id);
            _unsavedTags.remove(id);
            if (mounted) {
              setState(() {});
            }
          }
        });
    _tagSaves[id] = save;
  }

  bool _isOpened(ModelBase item) =>
      _pane?.openId != null &&
      !_isInMultiSelectMode &&
      item.getIdentifier() == _pane!.openId;

  /// Creates one line of small chips of all available tags below the item,
  /// which marks the tags assigned to the [item]. With the fast actions, a
  /// click on a chip assigns or removes its tag.
  Widget? _getGroupTags(ModelBase item) {
    final assigned = _unsavedTags[item.getIdentifier()] ?? item.getTags();
    if (assigned == null) {
      return null;
    }

    bool isAssigned(ModelBase tag) =>
        assigned.any((other) => other.getIdentifier() == tag.getIdentifier());
    final all = widget.availableTags?.whereType<ModelBase>().toList() ?? [];
    final editable =
        fastActionsEnabled &&
        widget.onChangedAvailableTags != null &&
        (widget.canEditTags?.call(item) ?? true);
    void toggle(ModelBase tag) => _changeTags(item, [
      for (var other in assigned)
        if (other.getIdentifier() != tag.getIdentifier()) other,
      if (!isAssigned(tag)) tag,
    ]);

    return Padding(
      padding: const EdgeInsets.only(top: WkdSpace.s1),
      child: SizedBox(
        height: _tagHeight,
        child: MouseDragScroll(
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var tag in all.isEmpty ? assigned : all)
                Padding(
                  padding: const EdgeInsets.only(right: WkdSpace.s1),
                  child: TagChip(
                    text: tag.getDisplayDescription(),
                    icon: tag.tagIcon,
                    active: isAssigned(tag),
                    onTap: editable ? () => toggle(tag) : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _selectCheckbox(int index, ModelBase item) {
    return Checkbox(
      splashRadius: 0,
      side: BorderSide.none,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(WkdShape.extraSmall)),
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
}

/// Width of the avatar with its caption (3.5rem).
const double _leadingWidth = WkdSpace.s4 * 3.5;

/// Size of the avatar of an item (2.5rem).
const double _avatarSize = WkdSize.control;

/// Height of the chips of the tags of an item (1.5rem).
const double _tagHeight = WkdSpace.s6;

/// First value of the actions of an item in its context menu.
const int _ownActionOffset = 1000;

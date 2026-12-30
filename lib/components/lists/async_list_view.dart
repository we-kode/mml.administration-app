import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/delete_selected_button.dart';
import 'package:mml_admin/components/lists/item_action.dart';
import 'package:mml_admin/components/lists/item_menu.dart';
import 'package:mml_admin/components/lists/item_tag_saves.dart';
import 'package:mml_admin/components/lists/item_tags.dart';
import 'package:mml_admin/components/lists/item_tile.dart';
import 'package:mml_admin/components/lists/list_add_button.dart';
import 'package:mml_admin/components/lists/list_folder_path.dart';
import 'package:mml_admin/components/lists/list_group_header.dart';
import 'package:mml_admin/components/lists/list_grouping.dart';
import 'package:mml_admin/components/lists/list_layout.dart';
import 'package:mml_admin/components/lists/list_message.dart';
import 'package:mml_admin/components/lists/list_selection_bar.dart';
import 'package:mml_admin/components/filter/wkd_search_bar.dart';
import 'package:mml_admin/components/common/expandable_fab.dart';
import 'package:mml_admin/components/lists/measured_list.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/components/lists/lazy_list_loader.dart';
import 'package:mml_admin/components/lists/list_subfilter_view.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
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
import 'package:mml_admin/models/common/shortcut_keys.dart';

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

  /// Groups of the items.
  late final ListGrouping _grouping = ListGrouping(
    items: () => _items,
    isShown: () => !(_subfilter?.filter.isGrouped ?? false),
    groupOf: (item) =>
        widget.groupOf == null ? item.getGroup(context) : widget.groupOf!(item),
  );

  /// Heights and positions of the rows.
  late final ListLayout _layout = ListLayout(_grouping, _scrollController);

  /// Changed tags of the items.
  late final ItemTagSaves _tagSaves = ItemTagSaves(() {
    if (mounted) {
      setState(() {});
    }
  });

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
    _layout.remeasure();
    _grouping.reset();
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
              Expanded(child: _createContent()),
            ],
          ),

          // Floating button.
          floatingActionButton: _header == null ? _createActionButton() : null,
        ),
      ),
    );
  }

  /// Creates the rows or, without any, the loading indicator or a message.
  Widget _createContent() {
    if (_loader.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_items!.totalCount == 0) {
      return ListMessage(onReload: _reload, text: widget.emptyText);
    }

    return MeasuredList(
      items: _items!,
      grouping: _grouping,
      layout: _layout,
      controller: _scrollController,
      measuredAtOnce: widget.isLocal ? 1 : _measuredAtOnce,
      isUniform: widget.isLocal,
      onRequest: _loader.request,
      onLayoutChanged: _changeLayout,
      tileBuilder: _createTile,
      tagsBuilder: _tags,
      headerBuilder: _groupHeader,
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

  bool _isSelected(ModelBase item) =>
      _selectedItems.any((e) => e.getIdentifier() == item.getIdentifier());

  /// Selects the [item] or removes it from the selection.
  void _toggleSelected(ModelBase item) => setState(
    () => _isSelected(item)
        ? _selectedItems.remove(item)
        : _selectedItems.add(item),
  );

  /// Starts the multi select mode, if necessary, with the [item].
  void _select(ModelBase item) {
    _isInMultiSelectMode = true;
    _toggleSelected(item);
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

    _changeLayout(() {
      apply();
      _layout.onItemsChanged(loading: _loader.isLoading, local: widget.isLocal);
    });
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

  /// Applies the [change] of the items or heights of the rows and keeps the
  /// visible items in place.
  void _changeLayout(VoidCallback change) {
    if (!mounted) {
      return;
    }

    final anchor = _layout.anchor();
    setState(change);
    if (!_loader.isLoading) {
      _layout.restore(anchor);
    }
  }

  /// Creates the floating button, which adds an item or expands to the sub
  /// actions, for lists without page header.
  Widget? _createActionButton() {
    if (!widget.showAddButton) {
      return null;
    }

    if (widget.subactions?.isNotEmpty ?? false) {
      return ExpandableFab(
        distance: 96.0,
        children: [
          for (final action in widget.subactions!)
            ActionButton(
              icon: action.icon,
              onPressed: action.onPressed == null
                  ? null
                  : () => _runSubaction(action),
            ),
        ],
      );
    }

    return FloatingActionButton(
      onPressed: _add,
      tooltip: AppLocalizations.of(context)!.add,
      child: const Icon(Symbols.add),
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
            _layout.remeasure();
          }),
          isSelected: fastActionsEnabled,
          icon: const Icon(Symbols.edit),
          selectedIcon: const Icon(Symbols.edit_off),
          tooltip: locales.fastActions,
        ),
      ...?widget.actions,
      if (_header != null && widget.showAddButton)
        ListAddButton(
          label: widget.addLabel,
          onAdd: widget.addItem == null ? null : _add,
          subactions: widget.subactions ?? const [],
          onSubaction: _runSubaction,
        ),
    ];
  }

  /// Runs the sub [action] and reloads the list, if it asks for it.
  Future<bool> _runSubaction(ActionButton action) async {
    var reload = await action.onPressed?.call() ?? false;
    if (reload) {
      _reloadData();
    }
    return reload;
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
                  if (widget.navState?.path case var path?)
                    ListFolderPath(
                      path: path,
                      onUp: widget.navState!.returnPressed,
                    ),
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
    _layout.scrollTo(index);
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
      _layout.scrollTo(index);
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

  /// Shows the menu of the [item] at the global [position].
  Future<void> _showMenu(ModelBase item, Offset position) async {
    if (_isInMultiSelectMode || !_hasMenu(item)) {
      return;
    }

    final choice = await showItemMenu(
      context,
      item: item,
      position: position,
      actions: item.isSelectable ? _itemActions([item]) : const [],
      onAction: (action) => _runAction(action.run, [item]),
      offersDelete: widget.deleteItems != null,
      onOpen: widget.editItem == null ? null : () => _openItem(item),
      onSelect: item.isSelectable ? () => _select(item) : null,
      onDelete: item.isDeletable && widget.deleteItems != null
          ? () => _deleteItems([item])
          : null,
    );
    if (mounted) {
      choice?.call();
    }
  }

  /// Whether the context menu of the [item] offers anything.
  bool _hasMenu(ModelBase item) =>
      widget.editItem != null ||
      item.isSelectable ||
      item.getItemActions(context).isNotEmpty;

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
      _grouping.reset();
      _layout.computeOffsets();
    }
  }

  /// Creates the row of the [item] at the [index], of which only the height is
  /// used, if it [isMeasured].
  Widget _createTile(ModelBase item, int index, {bool isMeasured = false}) {
    final tile = ItemTile(
      item: item,
      isMeasured: isMeasured,
      tags: isMeasured && item.getTags() != null
          ? SizedBox(height: _layout.tagsExtent)
          : _tags(item),
      overlay: isMeasured || _isInMultiSelectMode
          ? null
          : widget.avatarOverlay?.call(item),
      selected: _isOpened(item),
      focused: index == _focusIndex,
      selecting: _isInMultiSelectMode,
      checked: _isSelected(item),
      onChecked: () => _toggleSelected(item),
      onMenu: !_isInMultiSelectMode && _hasMenu(item)
          ? (position) => _showMenu(item, position)
          : null,
      onTap: widget.editItem == null && !_isInMultiSelectMode
          ? null
          : () {
              // The arrow keys go on from the clicked row.
              setState(() => _focusIndex = index);
              if (!_isInMultiSelectMode) {
                _openItem(item);
              } else if (item.isSelectable) {
                _toggleSelected(item);
              }
            },
      onLongPress: () {
        if (item.isSelectable) {
          _select(item);
        }
      },
    );
    return isMeasured
        ? tile
        : GestureDetector(
            onSecondaryTapUp: (details) =>
                _showMenu(item, details.globalPosition),
            child: tile,
          );
  }

  /// Creates the group header showing the [group] of the [item], which
  /// filters the list by the group, if the item offers a filter.
  Widget _groupHeader(ModelBase item, String group, {bool isMeasured = false}) {
    final filter = _subfilter == null || _isInMultiSelectMode
        ? null
        : widget.groupFilterOf?.call(item) ??
              (widget.groupOf == null ? item.getGroupFilter() : null);
    final (label, detail) = widget.groupLinesOf == null
        ? (group, null)
        : isMeasured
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

  bool _isOpened(ModelBase item) =>
      _pane?.openId != null &&
      !_isInMultiSelectMode &&
      item.getIdentifier() == _pane!.openId;

  /// Returns the tags shown below the [item], which are changed by a click
  /// with the fast actions, or null, if it has none.
  Widget? _tags(ModelBase item) {
    final assigned = _tagSaves.tagsOf(item);
    if (assigned == null) {
      return null;
    }

    final editable =
        fastActionsEnabled &&
        widget.onChangedAvailableTags != null &&
        (widget.canEditTags?.call(item) ?? true);
    return ItemTags(
      available: widget.availableTags?.whereType<ModelBase>().toList() ?? [],
      assigned: assigned,
      onChanged: editable
          ? (tags) => _tagSaves.change(
              item,
              tags,
              () => widget.onChangedAvailableTags!(item, tags),
            )
          : null,
    );
  }
}

/// Number of rows measured in one frame.
const int _measuredAtOnce = 150;

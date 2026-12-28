import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/filter/filter_tag_bar.dart';
import 'package:mml_admin/components/filter/filter_tag_chip.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/library/cover_grid.dart';
import 'package:mml_admin/components/lists/delete_selected_button.dart';
import 'package:mml_admin/components/lists/list_selection_bar.dart';
import 'package:mml_admin/components/lists/undeletable_hint.dart';
import 'package:mml_admin/components/upload/upload_drop_target.dart';
import 'package:mml_admin/extensions/library_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/library/cover.dart';
import 'package:mml_admin/models/shortcut_keys.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/permissions.dart';
import 'package:mml_admin/view_models/library/cover_actions.dart';
import 'package:mml_admin/view_models/library/covers.dart';
import 'package:mml_admin/view_models/page_header.dart';
import 'package:mml_admin/view_models/side_pane.dart';
import 'package:mml_admin/views/library/cover_edit.dart';
import 'package:provider/provider.dart';

/// Cover library as grid. Images are uploaded with the button or by dropping
/// them.
class CoversView extends StatefulWidget {
  /// Creates the view model; tests pass their own.
  final CoversViewModel Function()? createViewModel;

  /// Initializes the view.
  const CoversView({super.key, this.createViewModel});

  @override
  State<CoversView> createState() => _CoversViewState();
}

class _CoversViewState extends State<CoversView> {
  late final CoversViewModel _vm =
      widget.createViewModel?.call() ?? CoversViewModel();
  final PermissionService _permissions = PermissionService.getInstance();
  PageHeaderViewModel? _header;
  SidePaneController? _pane;

  bool get _canCreate => _permissions.can([Permissions.coversCreate]);

  bool get _canDelete => _permissions.can([Permissions.coversDelete]);

  @override
  void initState() {
    super.initState();
    _vm.addListener(_update);
    _vm.reload();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _header = Provider.of<PageHeaderViewModel?>(context, listen: false);
    var pane = Provider.of<SidePaneController?>(context, listen: false);
    if (pane != _pane) {
      _pane?.removeListener(_update);
      _pane?.saves.removeListener(_vm.reload);
      _pane = pane;
      _pane?.addListener(_update);
      _pane?.saves.addListener(_vm.reload);
    }
  }

  @override
  void dispose() {
    _header?.hide(this);
    _pane?.removeListener(_update);
    _pane?.saves.removeListener(_vm.reload);
    _vm.removeListener(_update);
    _vm.dispose();
    super.dispose();
  }

  void _update() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _open(Cover? cover) async {
    var saved = await showSideSheet<bool>(
      context: context,
      reopen: cover != null,
      itemId: cover?.coverId,
      builder: (context) => CoverEditDialog(id: cover?.coverId),
    );
    if ((saved ?? false) && mounted) {
      await _vm.reload();
    }
  }

  Future<void> _delete(List<String> ids) async {
    if (await CoverActions.delete(context, ids) && mounted) {
      _vm.setSelecting(false);
      await _vm.reload();
    }
  }

  Future<void> _upload(List<String> paths) async {
    await CoverActions.upload(AppLocalizations.of(context)!, paths);
    if (mounted) {
      await _vm.reload();
    }
  }

  Future<void> _showMenu(Cover cover, Offset position) async {
    if (_vm.selecting) {
      return;
    }

    var locales = AppLocalizations.of(context)!;
    var overlay =
        Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
    var error = Theme.of(context).colorScheme.error;
    PopupMenuItem<VoidCallback> item(
      IconData icon,
      String label,
      VoidCallback action, {
      Color? color,
    }) => PopupMenuItem(
      value: action,
      child: Row(
        spacing: WkdSpace.s3,
        children: [
          Icon(icon, color: color),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
    var action = await showMenu<VoidCallback>(
      context: context,
      position: RelativeRect.fromRect(
        overlay.globalToLocal(position) & Size.zero,
        Offset.zero & overlay.size,
      ),
      items: [
        item(Symbols.edit, locales.edit, () => _open(cover)),
        item(
          Symbols.download,
          locales.download,
          () => CoverActions.download(locales, cover),
        ),
        item(Symbols.check_box, locales.select, () => _vm.toggle(cover)),
        if (_canDelete) const PopupMenuDivider(),
        if (_canDelete && cover.isDeletable)
          item(
            Symbols.delete,
            locales.remove,
            () => _delete([cover.coverId!]),
            color: error,
          )
        else if (_canDelete)
          PopupMenuItem(
            enabled: false,
            child: UndeletableHint(
              reason: locales.stillUsed(locales.coverUsage(cover)),
            ),
          ),
      ],
    );
    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    _header?.show(
      this,
      search: _vm.selecting ? null : _vm.search,
      onSearch: _vm.onSearch,
      count: _vm.total,
      actions: _vm.selecting ? const [] : _actions(locales),
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f5): _vm.reload,
        if (_vm.selecting)
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              _vm.setSelecting(false),
        if (_vm.selecting && _canDelete)
          for (var key in ShortcutKeys.deleteKeys)
            SingleActivator(key): () {
              if (_undeletable(locales).isEmpty) {
                _delete([..._vm.selected]);
              }
            },
        if (_canCreate)
          ShortcutKeys.activator(LogicalKeyboardKey.keyN): () => _open(null),
      },
      child: Focus(
        autofocus: true,
        child: UploadDropTarget(
          enabled: _canCreate,
          hint: locales.coverDrop,
          onDrop: _upload,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: WkdSpace.s4,
                  vertical: WkdSpace.s2,
                ),
                child: _vm.selecting
                    ? _selectionBar(locales)
                    : _filters(locales),
              ),
              Expanded(
                child: CoverGrid(
                  viewModel: _vm,
                  openId: _pane?.openId,
                  onTap: _vm.selecting ? _vm.toggle : _open,
                  onContextMenu: _showMenu,
                  onLongPress: _vm.toggle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Returns for each selected cover still used, what prevents deleting it.
  List<String> _undeletable(AppLocalizations locales) => [
    for (var cover in _vm.selection)
      if (!cover.isDeletable) locales.stillUsed(locales.coverUsage(cover)),
  ];

  List<Widget> _actions(AppLocalizations locales) => [
    IconButton(
      onPressed: _vm.reload,
      icon: const Icon(Symbols.refresh),
      tooltip: locales.reload,
    ),
    if (_canCreate)
      FilledButton.tonalIcon(
        onPressed: () => _open(null),
        icon: const Icon(Symbols.add),
        label: Text(locales.add),
      ),
  ];

  Widget _filters(AppLocalizations locales) => FilterTagBar(
    tags: [
      FilterTagChip(
        label: locales.unassigned,
        icon: Symbols.link_off,
        active: _vm.unassigned,
        onPressed: () => _vm.unassigned = !_vm.unassigned,
        onCleared: () => _vm.unassigned = false,
      ),
    ],
  );

  Widget _selectionBar(AppLocalizations locales) => ListSelectionBar(
    count: _vm.selected.length,
    onCancel: () => _vm.setSelecting(false),
    onSelectLoaded: _vm.selectLoaded,
    actions: [
      IconButton(
        onPressed: _vm.selected.isEmpty
            ? null
            : () => CoverActions.downloadAll(locales, _vm.selection),
        icon: const Icon(Symbols.download),
        tooltip: locales.download,
      ),
      if (_canDelete)
        DeleteSelectedButton(
          undeletable: _undeletable(locales),
          onPressed: _vm.selected.isEmpty
              ? null
              : () => _delete([..._vm.selected]),
        ),
    ],
  );
}

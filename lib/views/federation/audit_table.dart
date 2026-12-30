import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mml_admin/components/common/mouse_drag_scroll.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/components/filter/date_range_dialog.dart';
import 'package:mml_admin/components/common/horizontal_spacer.dart';
import 'package:mml_admin/components/common/progress_ring.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/federation/audit_action.dart';
import 'package:mml_admin/models/federation/audit_entry.dart';
import 'package:mml_admin/models/federation/audit_sort_field.dart';
import 'package:mml_admin/models/federation/audit_status.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/models/federation/transfer_progress.dart';
import 'package:mml_admin/models/federation/audit_filter.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/common/select_option.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/federation/audit.dart';
import 'package:mml_admin/views/federation/audit_entry_pane.dart';
import 'package:mml_admin/views/federation/audit_column.dart';
import 'package:mml_admin/views/federation/audit_icons.dart';

/// Paged table of the audit log with a fixed header and footer, sortable,
/// filterable and resizable columns and a selection of entries. Only the rows
/// scroll; the table scrolls horizontally if the columns are wider than the
/// available space.
class AuditTable extends StatefulWidget {
  /// The view model providing the entries.
  final AuditViewModel vm;

  /// Initializes the table.
  const AuditTable({super.key, required this.vm});

  @override
  State<AuditTable> createState() => _AuditTableState();
}

class _AuditTableState extends State<AuditTable> {
  static const double _rowHeight = WkdSpace.s12;
  static const double _checkboxWidth = WkdSpace.s12;
  static const double _minColumnWidth = WkdSpace.s4 * 5;

  final ScrollController _horizontal = ScrollController();
  final ScrollController _vertical = ScrollController();
  final FocusNode _focus = FocusNode();

  /// Id of the entry, whose details are shown.
  String? _openId;

  /// The widths of the columns changed by the admin, by column index.
  final Map<int, double> _widths = {};

  AuditViewModel get vm => widget.vm;

  @override
  void dispose() {
    _horizontal.dispose();
    _vertical.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Shows the details of the entry at [index] next to the table, which
  /// keeps the focus, so the arrow keys go on to the next entries.
  void _open(int index) {
    var entry = vm.rows[index];
    setState(() => _openId = entry.entryId);
    _reveal(index);
    // The route of the pane takes the focus, when it is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focus.requestFocus();
      }
    });
    showSideSheet<void>(
      context: context,
      builder: (context) => AuditEntryPane(entry: entry),
    ).then((_) {
      if (mounted && _openId == entry.entryId) {
        setState(() => _openId = null);
      }
    });
  }

  /// Opens the entry [delta] rows below the open one.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    var delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => 1,
      LogicalKeyboardKey.arrowUp => -1,
      _ => 0,
    };
    if (delta == 0 || vm.rows.isEmpty) {
      return KeyEventResult.ignored;
    }
    var current = vm.rows.indexWhere((e) => e.entryId == _openId);
    _open(
      current < 0
          ? (delta > 0 ? 0 : vm.rows.length - 1)
          : (current + delta).clamp(0, vm.rows.length - 1),
    );
    return KeyEventResult.handled;
  }

  /// Scrolls the row at [index] into view.
  void _reveal(int index) {
    if (!_vertical.hasClients) {
      return;
    }
    var position = _vertical.position;
    var top = index * _rowHeight;
    if (top < position.pixels) {
      _vertical.jumpTo(top);
    } else if (top + _rowHeight >
        position.pixels + position.viewportDimension) {
      _vertical.jumpTo(top + _rowHeight - position.viewportDimension);
    }
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;
    var columns = _columns(context, locales);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(WkdShape.medium),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(WkdShape.medium),
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  var widths = _columnWidths(columns, constraints.maxWidth);
                  var tableWidth = widths.fold(_checkboxWidth, (a, b) => a + b);
                  return Scrollbar(
                    controller: _horizontal,
                    child: MouseDragScroll(
                      child: SingleChildScrollView(
                        controller: _horizontal,
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: tableWidth,
                          child: _createTable(context, columns, widths),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Divider(height: 1, color: colors.outlineVariant),
            _createFooter(context),
          ],
        ),
      ),
    );
  }

  /// Returns the widths of the [columns]. The last column fills the space left.
  List<double> _columnWidths(List<AuditColumn> columns, double available) {
    var widths = [
      for (var i = 0; i < columns.length; i++) _widths[i] ?? columns[i].width,
    ];
    var used = widths.fold(_checkboxWidth, (a, b) => a + b) - widths.last;
    if (available - used > widths.last) {
      widths[widths.length - 1] = available - used;
    }
    return widths;
  }

  Widget _createTable(
    BuildContext context,
    List<AuditColumn> columns,
    List<double> widths,
  ) {
    var locales = AppLocalizations.of(context)!;
    var colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          height: WkdSpace.s4 * 3.5,
          color: colors.surfaceContainerHigh,
          child: Row(
            children: [
              SizedBox(
                width: _checkboxWidth,
                child: Checkbox(
                  tristate: true,
                  value: vm.pageSelection,
                  onChanged: vm.rows.isEmpty
                      ? null
                      : (_) => vm.selectPage(vm.pageSelection != true),
                ),
              ),
              for (var i = 0; i < columns.length; i++)
                SizedBox(
                  width: widths[i],
                  child: Row(
                    children: [
                      Expanded(
                        child: _pad(_createHeaderCell(context, columns[i])),
                      ),
                      _createResizeHandle(context, i, widths[i]),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 2,
          child: vm.loading ? const LinearProgressIndicator() : null,
        ),
        Expanded(
          child: vm.rows.isEmpty
              ? Center(child: vm.loading ? null : Text(locales.noData))
              : Focus(
                  focusNode: _focus,
                  onKeyEvent: _onKey,
                  child: ListView.builder(
                    controller: _vertical,
                    itemCount: vm.rows.length,
                    itemExtent: _rowHeight,
                    itemBuilder: (context, index) => _createRow(
                      context,
                      columns,
                      widths,
                      vm.rows[index],
                      index,
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _createResizeHandle(BuildContext context, int index, double width) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) => setState(() {
          var next = (_widths[index] ?? width) + details.delta.dx;
          _widths[index] = next < _minColumnWidth ? _minColumnWidth : next;
        }),
        onDoubleTap: () => setState(() => _widths.remove(index)),
        child: VerticalDivider(
          width: WkdSpace.s2,
          indent: WkdSpace.s3,
          endIndent: WkdSpace.s3,
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
    );
  }

  static Widget _pad(Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s2),
      child: child,
    );
  }

  List<AuditColumn> _columns(BuildContext context, AppLocalizations locales) {
    var filter = vm.filter;
    return [
      AuditColumn(
        label: locales.date,
        width: WkdSpace.s4 * 11.875,
        sortField: AuditSortField.timestamp,
        filterActive: filter.dates != null,
        onFilter: () async {
          var dates = await showDateRangeDialog(context, initial: filter.dates);
          if (dates != null) {
            filter.dates = dates;
          }
        },
        onClearFilter: () => filter.dates = null,
        content: (entry) =>
            Text(DateFormat.yMd().add_Hms().format(entry.timestamp.toLocal())),
      ),
      AuditColumn(
        label: locales.auditResult,
        width: WkdSpace.s4 * 7,
        sortField: AuditSortField.status,
        filterActive: filter.statuses.isNotEmpty,
        filterInverted: filter.isInverted(AuditFilter.status),
        onFilter: () async {
          var values = await _selectValues(
            context,
            AuditFilter.status,
            filter.statuses,
            [
              for (var status in AuditStatus.values)
                SelectOption(status, AuditEntry.statusText(status, locales)),
            ],
          );
          if (values != null) {
            filter.statuses = values.cast<int>();
          }
        },
        onClearFilter: () => filter.statuses = [],
        content: (entry) {
          var icon = Tooltip(
            message: entry.statusName(locales),
            child: statusIcon(context, entry.status),
          );
          var fraction = transferFraction(entry.transferred, entry.size);
          if (fraction == null) {
            return icon;
          }

          return Align(
            alignment: Alignment.centerLeft,
            child: Tooltip(
              message: entry.statusName(locales),
              child: ProgressRing(value: fraction),
            ),
          );
        },
      ),
      AuditColumn(
        label: locales.auditDirection,
        width: WkdSpace.s4 * 7,
        sortField: AuditSortField.direction,
        filterActive: filter.directions.isNotEmpty,
        filterInverted: filter.isInverted(AuditFilter.direction),
        onFilter: () async {
          var values = await _selectValues(
            context,
            AuditFilter.direction,
            filter.directions,
            [
              for (var direction in [
                SyncDirection.incoming,
                SyncDirection.outgoing,
              ])
                SelectOption(
                  direction,
                  AuditEntry.directionText(direction, locales),
                ),
            ],
          );
          if (values != null) {
            filter.directions = values.cast<int>();
          }
        },
        onClearFilter: () => filter.directions = [],
        content: (entry) => Tooltip(
          message: entry.directionName(locales),
          child: directionIcon(context, entry.direction),
        ),
      ),
      AuditColumn(
        label: locales.auditAction,
        width: WkdSpace.s4 * 15,
        sortField: AuditSortField.action,
        filterActive: filter.actions.isNotEmpty,
        filterInverted: filter.isInverted(AuditFilter.action),
        onFilter: () async {
          var values =
              await _selectValues(context, AuditFilter.action, filter.actions, [
                for (var action in AuditAction.values)
                  SelectOption(action, AuditEntry.actionText(action, locales)),
              ]);
          if (values != null) {
            filter.actions = values.cast<int>();
          }
        },
        onClearFilter: () => filter.actions = [],
        content: (entry) => _text(entry.actionName(locales)),
      ),
      AuditColumn(
        label: locales.instance,
        width: WkdSpace.s4 * 9,
        sortField: AuditSortField.instance,
        filterActive: filter.instances.isNotEmpty,
        filterInverted: filter.isInverted(AuditFilter.instance),
        onFilter: () async {
          var values = await _selectValues(
            context,
            AuditFilter.instance,
            filter.instances,
            [
              for (var instance in vm.instances)
                SelectOption(instance, instance),
            ],
          );
          if (values != null) {
            filter.instances = values.cast<String>();
          }
        },
        onClearFilter: () => filter.instances = [],
        content: (entry) => _text(entry.instance),
      ),
      AuditColumn(
        label: locales.records,
        width: WkdSpace.s4 * 6,
        numeric: true,
        content: (entry) =>
            Text(entry.recordIds.isEmpty ? '' : '${entry.recordIds.length}'),
      ),
      AuditColumn(
        label: locales.auditMessage,
        width: WkdSpace.s4 * 20,
        content: (entry) => Tooltip(
          message: entry.message ?? '',
          child: _text(entry.message ?? ''),
        ),
      ),
    ];
  }

  Widget _createHeaderCell(BuildContext context, AuditColumn column) {
    var theme = Theme.of(context);
    var sort = column.sortField == null
        ? null
        : vm.filter.sortOf(column.sortField!);
    var label = Row(
      mainAxisAlignment: column.numeric
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            column.label,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
        ),
        if (sort != null) ...[
          Icon(
            sort.descending ? Symbols.arrow_downward : Symbols.arrow_upward,
            size: WkdSpace.s4,
          ),
          if (vm.filter.sort.length > 1)
            Text('${sort.priority}', style: theme.textTheme.labelSmall),
        ],
      ],
    );

    return Row(
      children: [
        Flexible(
          child: column.sortField == null
              ? label
              : InkWell(
                  onTap: () => vm.filter.cycleSort(column.sortField!),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: WkdSpace.s2),
                    child: label,
                  ),
                ),
        ),
        if (column.onFilter != null)
          _iconButton(
            icon: Icon(
              column.filterActive && column.filterInverted
                  ? Symbols.filter_list_off
                  : Symbols.filter_list,
              fill: column.filterActive ? 1 : 0,
              color: column.filterActive ? theme.colorScheme.primary : null,
            ),
            tooltip: AppLocalizations.of(context)!.filter,
            onPressed: column.onFilter!,
          ),
        if (column.filterActive)
          _iconButton(
            icon: const Icon(Symbols.close),
            tooltip: AppLocalizations.of(context)!.auditFilterRemove,
            onPressed: column.onClearFilter!,
          ),
      ],
    );
  }

  Widget _createRow(
    BuildContext context,
    List<AuditColumn> columns,
    List<double> widths,
    AuditEntry entry,
    int index,
  ) {
    var colors = Theme.of(context).colorScheme;
    var selected = vm.isSelected(entry.entryId);

    return Material(
      color: selected
          ? colors.secondaryContainer
          : entry.entryId == _openId
          ? colors.surfaceContainerHighest
          : Colors.transparent,
      child: InkWell(
        onTap: () => _open(index),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.outlineVariant)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: _checkboxWidth,
                child: Checkbox(
                  value: selected,
                  onChanged: (value) =>
                      vm.select(entry.entryId, value ?? false),
                ),
              ),
              for (var i = 0; i < columns.length; i++)
                SizedBox(
                  width: widths[i],
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: WkdSpace.s2,
                      right: WkdSpace.s4,
                    ),
                    child: Align(
                      alignment: columns[i].numeric
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      // Keeps the tooltips of the cells apart, merged tooltips
                      // break the accessibility tree on Windows.
                      child: Semantics(
                        container: true,
                        child: columns[i].content(entry),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _createFooter(BuildContext context) {
    var locales = MaterialLocalizations.of(context);
    var first = vm.firstRow;
    var last = first + vm.rowsPerPage;
    var total = vm.totalCount;
    var isLastPage = last >= total;

    return SizedBox(
      height: WkdSpace.s4 * 3.5,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(locales.rowsPerPageTitle),
          horizontalSpacer,
          DropdownButton<int>(
            value: vm.rowsPerPage,
            underline: const SizedBox.shrink(),
            items: [
              for (var count in const [25, 50, 100])
                DropdownMenuItem(value: count, child: Text('$count')),
            ],
            onChanged: vm.changeRowsPerPage,
          ),
          const SizedBox(width: WkdSpace.s8),
          Text(
            total == 0
                ? '0'
                : locales.pageRowsInfoTitle(
                    first + 1,
                    isLastPage ? total : last,
                    total,
                    false,
                  ),
          ),
          const SizedBox(width: WkdSpace.s4),
          IconButton(
            icon: const Icon(Symbols.first_page),
            tooltip: locales.firstPageTooltip,
            onPressed: first > 0 ? () => vm.goTo(0) : null,
          ),
          IconButton(
            icon: const Icon(Symbols.chevron_left),
            tooltip: locales.previousPageTooltip,
            onPressed: first > 0 ? () => vm.goTo(first - vm.rowsPerPage) : null,
          ),
          IconButton(
            icon: const Icon(Symbols.chevron_right),
            tooltip: locales.nextPageTooltip,
            onPressed: isLastPage ? null : () => vm.goTo(last),
          ),
          IconButton(
            icon: const Icon(Symbols.last_page),
            tooltip: locales.lastPageTooltip,
            onPressed: isLastPage ? null : () => vm.goTo(total - 1),
          ),
          const SizedBox(width: WkdSpace.s2),
        ],
      ),
    );
  }

  // selects the values of the column filter [name] and whether they are excluded
  Future<List<dynamic>?> _selectValues(
    BuildContext context,
    String name,
    Set<dynamic> selected,
    List<SelectOption> options,
  ) async {
    final result = await showDialog<(List<dynamic>, bool)>(
      barrierDismissible: false,
      context: context,
      builder: (context) => AsyncSelectListDialog(
        loadData: ({filter, offset, take}) async {
          var text = filter?.toLowerCase() ?? '';
          var items = options
              .where((option) => option.label.toLowerCase().contains(text))
              .toList();
          return ModelList(items, 0, items.length);
        },
        initialSelected: selected.toList(),
        initialExcluded: vm.filter.isInverted(name),
      ),
    );
    if (result == null) {
      return null;
    }

    vm.filter.setInverted(name, result.$2);
    return result.$1;
  }

  static Widget _text(String text) {
    return Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
  }

  static Widget _iconButton({
    required Widget icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: icon,
      tooltip: tooltip,
      iconSize: 18,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(
        width: WkdSpace.s4 * 1.75,
        height: WkdSpace.s4 * 1.75,
      ),
      onPressed: onPressed,
    );
  }
}

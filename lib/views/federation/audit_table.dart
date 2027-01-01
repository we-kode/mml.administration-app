import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mml_admin/components/common/mouse_drag_scroll.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/federation/audit.dart';
import 'package:mml_admin/views/federation/audit_columns.dart';
import 'package:mml_admin/views/federation/audit_entry_pane.dart';
import 'package:mml_admin/views/federation/audit_column.dart';
import 'package:mml_admin/views/federation/audit_footer.dart';
import 'package:mml_admin/views/federation/audit_header_cell.dart';
import 'package:mml_admin/views/federation/audit_row.dart';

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
    var colors = Theme.of(context).colorScheme;
    var columns = auditColumns(context, vm);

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
                  var tableWidth = widths.fold(
                    AuditRow.checkboxWidth,
                    (a, b) => a + b,
                  );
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
            AuditFooter(vm: vm),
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
    var used =
        widths.fold(AuditRow.checkboxWidth, (a, b) => a + b) - widths.last;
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
                width: AuditRow.checkboxWidth,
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
                        child: _pad(
                          AuditHeaderCell(vm: vm, column: columns[i]),
                        ),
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
                    itemBuilder: (context, index) => AuditRow(
                      vm: vm,
                      entry: vm.rows[index],
                      columns: columns,
                      widths: widths,
                      isOpen: vm.rows[index].entryId == _openId,
                      onTap: () => _open(index),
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
}

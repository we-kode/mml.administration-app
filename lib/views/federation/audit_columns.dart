import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_ring.dart';
import 'package:mml_admin/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_admin/components/filter/date_range_dialog.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/common/select_option.dart';
import 'package:mml_admin/models/federation/audit_action.dart';
import 'package:mml_admin/models/federation/audit_entry.dart';
import 'package:mml_admin/models/federation/audit_filter.dart';
import 'package:mml_admin/models/federation/audit_sort_field.dart';
import 'package:mml_admin/models/federation/audit_status.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';
import 'package:mml_admin/models/federation/transfer_progress.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/federation/audit.dart';
import 'package:mml_admin/views/federation/audit_column.dart';
import 'package:mml_admin/views/federation/audit_icons.dart';

/// Returns the columns of the audit table with the filters of the [vm].
List<AuditColumn> auditColumns(BuildContext context, AuditViewModel vm) {
  var locales = AppLocalizations.of(context)!;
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
          vm,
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
          vm,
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
        var values = await _selectValues(
          context,
          vm,
          AuditFilter.action,
          filter.actions,
          [
            for (var action in AuditAction.values)
              SelectOption(action, AuditEntry.actionText(action, locales)),
          ],
        );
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
          vm,
          AuditFilter.instance,
          filter.instances,
          [for (var instance in vm.instances) SelectOption(instance, instance)],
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

// selects the values of the column filter [name] and whether they are excluded
Future<List<dynamic>?> _selectValues(
  BuildContext context,
  AuditViewModel vm,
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

Widget _text(String text) =>
    Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);

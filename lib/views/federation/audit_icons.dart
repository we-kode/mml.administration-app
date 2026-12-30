import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_admin/models/federation/audit_status.dart';
import 'package:mml_admin/models/federation/sync_direction.dart';

/// Returns the colored icon of the [status], see [AuditStatus].
Icon statusIcon(BuildContext context, int status) {
  switch (status) {
    case AuditStatus.success:
      return Icon(
        Symbols.check_circle,
        color: Theme.of(context).extension<WkdStatusColors>()?.success,
      );
    case AuditStatus.failed:
      return Icon(Symbols.error, color: Theme.of(context).colorScheme.error);
    case AuditStatus.pending:
      return Icon(
        Symbols.schedule,
        color: Theme.of(context).colorScheme.primary,
      );
    default:
      return Icon(
        Symbols.skip_next,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      );
  }
}

/// Returns the colored icon of the [direction], see [SyncDirection].
Icon directionIcon(BuildContext context, int direction) {
  var colors = Theme.of(context).colorScheme;
  return Icon(
    SyncDirection.icon(direction),
    color: direction == SyncDirection.outgoing
        ? colors.primary
        : colors.secondary,
  );
}

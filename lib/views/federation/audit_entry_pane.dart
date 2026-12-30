import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/form_pane.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/federation/audit_entry.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Details of an audit log entry in sections, shown in the side pane next to
/// the table, which keeps the keyboard focus.
class AuditEntryPane extends StatelessWidget {
  /// The shown entry.
  final AuditEntry entry;

  /// Initializes the pane.
  const AuditEntryPane({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return FormPane(
      title: entry.actionName(locales),
      readOnly: true,
      autofocus: false,
      onClose: () => Navigator.pop(context),
      child: SelectionArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormSectionTitle(locales.general),
            _value(
              context,
              locales.date,
              DateFormat.yMd().add_Hms().format(entry.timestamp.toLocal()),
            ),
            _value(context, locales.auditResult, entry.statusName(locales)),
            _value(
              context,
              locales.auditDirection,
              entry.directionName(locales),
            ),
            if (entry.transactionId != null)
              _value(context, locales.auditTransaction, entry.transactionId!),
            FormSectionTitle(locales.peers),
            _value(context, locales.auditSource, entry.source),
            _value(context, locales.auditTarget, entry.target),
            if (entry.message?.isNotEmpty ?? false) ...[
              FormSectionTitle(locales.auditMessage),
              Text(entry.message!),
            ],
            if (entry.recordIds.isNotEmpty) ...[
              FormSectionTitle(locales.records),
              for (var title in entry.recordTitles(locales.auditRecordRemoved))
                Padding(
                  padding: const EdgeInsets.only(bottom: WkdSpace.s1),
                  child: Text(title),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _value(BuildContext context, String label, String value) {
    var theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: WkdSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(value),
        ],
      ),
    );
  }
}

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/section_dropdown.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/services/federation/federation.dart';
import 'package:mml_admin/view_models/settings/settings_sync.dart';

/// Settings of the synchronization with partners.
class SettingsSync extends StatelessWidget {
  /// View model of the synchronization.
  final SettingsSyncViewModel vm;

  /// Initializes the settings.
  const SettingsSync({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: const Icon(Symbols.history),
            title: Text(locales.auditRetention),
            subtitle: Text(locales.auditRetentionInfo),
            trailing: SectionDropdown<int>(
              values: AuditRetention.allowedDays,
              selected: vm.auditRetentionDays,
              label: (days) => _label(locales, days),
              enabled: vm.canChange,
              onSelected: vm.setAuditRetention,
            ),
          ),
        ],
      ),
    );
  }

  String _label(AppLocalizations locales, int days) {
    switch (days) {
      case 7:
        return locales.cacheRangeWeek;
      case 30:
        return locales.cacheRangeMonth;
      case 90:
        return locales.retentionThreeMonths;
      case 180:
        return locales.retentionSixMonths;
      case 365:
        return locales.cacheRangeYear;
      default:
        return locales.cacheRangeNever;
    }
  }
}

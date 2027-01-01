import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/section_dropdown.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_status.dart';
import 'package:mml_admin/services/statistics/statistics.dart';
import 'package:mml_admin/view_models/settings/settings.dart';

/// Collection and retention of the statistics.
class SettingsStatistics extends StatelessWidget {
  /// View model of the settings.
  final SettingsViewModel vm;

  /// State of the statistics.
  final StatisticsStatus status;

  /// Initializes the settings.
  const SettingsStatistics({super.key, required this.vm, required this.status});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WkdSwitchTile(
          secondary: const Icon(Symbols.monitoring),
          title: Text(locales.statisticsEnabled),
          subtitle: Text(locales.statisticsEnabledInfo),
          value: status.enabled,
          onChanged: (value) => vm.updateStatisticsSetting(
            StatisticsService.enabledSettingKey,
            value,
          ),
        ),
        ListTile(
          leading: const Icon(Symbols.calendar_month),
          title: Text(locales.statisticsRetentionDays),
          subtitle: Text(locales.statisticsRetentionDaysInfo),
          trailing: SectionDropdown<int>(
            values: StatisticsStatus.retentionDayChoices,
            selected: status.retentionDays,
            label: locales.daysCount,
            onSelected: (value) => vm.updateStatisticsSetting(
              StatisticsService.retentionDaysSettingKey,
              value,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Symbols.date_range),
          title: Text(locales.statisticsYears),
          subtitle: Text(locales.statisticsYearsInfo),
          trailing: SectionDropdown<int>(
            values: StatisticsStatus.yearChoices,
            selected: status.years,
            label: locales.yearsCount,
            onSelected: (value) => vm.updateStatisticsSetting(
              StatisticsService.yearsSettingKey,
              value,
            ),
          ),
        ),
      ],
    );
  }
}

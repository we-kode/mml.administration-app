import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/forms/section_dropdown.dart';
import 'package:mml_admin/extensions/records/record_grouping.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/types/records/record_grouping.dart';
import 'package:mml_admin/view_models/settings/settings_records.dart';

/// Grouping of the records list.
class SettingsRecords extends StatelessWidget {
  /// View model of the list settings.
  final SettingsRecordsViewModel vm;

  /// Initializes the settings.
  const SettingsRecords({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: const Icon(Symbols.view_agenda),
            title: Text(locales.grouping),
            subtitle: Text(locales.groupingInfo),
            trailing: SectionDropdown<RecordGrouping>(
              values: RecordGrouping.values,
              selected: vm.grouping,
              label: (grouping) => grouping.label(locales),
              onSelected: vm.setGrouping,
            ),
          ),
          // only the date and album groups have two lines to swap
          if (vm.grouping == RecordGrouping.dateAndAlbum)
            WkdSwitchTile(
              secondary: const Icon(Symbols.swap_vert),
              title: Text(locales.groupAlbumFirst),
              value: vm.groupAlbumFirst,
              onChanged: vm.setGroupAlbumFirst,
            ),
        ],
      ),
    );
  }
}

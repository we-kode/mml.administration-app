import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/section_dropdown.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/settings/settings_cache.dart';

/// Duration and size of the image cache of the app.
class SettingsCache extends StatelessWidget {
  /// View model of the cache.
  final SettingsCacheViewModel vm;

  /// Initializes the settings.
  const SettingsCache({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: const Icon(Symbols.avg_pace),
            title: Text(locales.cacheRemoveTime),
            subtitle: Text(locales.cacheRemoveTimeInfo),
            trailing: SectionDropdown<int>(
              values: const [7, 30, 365, 3650],
              selected: vm.duration,
              label: (days) => switch (days) {
                7 => locales.cacheRangeWeek,
                30 => locales.cacheRangeMonth,
                365 => locales.cacheRangeYear,
                _ => locales.cacheRangeNever,
              },
              onSelected: vm.setDuration,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(WkdSpace.s4),
            child: ValueListenableBuilder<double>(
              valueListenable: vm.size,
              builder: (context, size, _) => FilledButton.tonalIcon(
                onPressed: () => vm.clear(context),
                icon: const Icon(Symbols.delete_sweep),
                label: Text(
                  '${locales.cacheRemove} (${size.toStringAsFixed(2)} MB)',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

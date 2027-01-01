import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/common/sub_navigation.dart';
import 'package:mml_admin/extensions/settings/settings_category.dart';
import 'package:mml_admin/theme/wkd_breakpoint.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/settings/settings_category.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/view_models/main/page_header.dart';
import 'package:mml_admin/view_models/main/side_pane.dart';
import 'package:mml_admin/view_models/settings/settings_forms.dart';
import 'package:mml_admin/views/settings/categories/settings_account.dart';
import 'package:mml_admin/views/settings/categories/settings_ai.dart';
import 'package:mml_admin/views/settings/categories/settings_appearance.dart';
import 'package:mml_admin/views/settings/categories/settings_cache.dart';
import 'package:mml_admin/views/settings/categories/settings_devices.dart';
import 'package:mml_admin/views/settings/categories/settings_info.dart';
import 'package:mml_admin/views/settings/categories/settings_records.dart';
import 'package:mml_admin/views/settings/categories/settings_share.dart';
import 'package:mml_admin/views/settings/categories/settings_shortcuts.dart';
import 'package:mml_admin/views/settings/categories/settings_statistics.dart';
import 'package:mml_admin/views/settings/categories/settings_storage.dart';
import 'package:mml_admin/views/settings/categories/settings_sync.dart';
import 'package:mml_admin/views/settings/categories/settings_upload.dart';
import 'package:provider/provider.dart';

/// Screen to modify own app settings. Wide windows show the categories next
/// to the settings of the selected category, narrow windows show the
/// categories first and the settings of a category on a page of its own.
class SettingsScreen extends StatefulWidget {
  /// Initializes the instance.
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  SettingsCategory? _selected;
  final TextEditingController _search = TextEditingController();
  PageHeaderViewModel? _header;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _header = Provider.of<PageHeaderViewModel?>(context, listen: false);
    _showHeader(null);
  }

  /// Shows the search, the [title] of the shown category and the
  /// [navigation] of the categories in the page header.
  void _showHeader(String? title, {Widget? navigation}) {
    _header?.show(
      this,
      search: _search,
      onSearch: (text) => setState(() => _query = text.trim().toLowerCase()),
      title: title,
      navigation: navigation,
    );
  }

  @override
  void dispose() {
    _header?.hide(this);
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsViewModel>(
            create: (context) => SettingsViewModel(),
          ),
          ChangeNotifierProvider<SettingsForms>(
            create: (context) => SettingsForms(
              Provider.of<SidePaneController?>(context, listen: false),
            ),
          ),
        ],
        builder: (context, _) {
          var vm = Provider.of<SettingsViewModel>(context, listen: false);
          return AsyncContent<bool>(
            load: () => vm.init(context),
            builder: (context, result) {
              return ListenableBuilder(
                listenable: vm,
                builder: (context, _) =>
                    MediaQuery.sizeOf(context).width >= WkdBreakpoint.expanded
                    ? _wide(context, vm)
                    : _narrow(context, vm),
              );
            },
          );
        },
      ),
    );
  }

  /// Shows the [category] and closes the form of the previous one, unless the
  /// admin keeps its unsaved changes.
  Future<void> _select(BuildContext context, SettingsCategory category) async {
    if (await Provider.of<SettingsForms>(
          context,
          listen: false,
        ).leave(context) &&
        mounted) {
      setState(() => _selected = category);
    }
  }

  /// Categories the admin may see, which match the search.
  List<SettingsCategory> _found(SettingsViewModel vm) => [
    for (var category in vm.categories)
      if (_query.isEmpty ||
          _keywords(
            vm,
            category,
          ).any((keyword) => keyword.toLowerCase().contains(_query)))
        category,
  ];

  /// Names of the [category] and of its settings, which the search finds.
  List<String> _keywords(SettingsViewModel vm, SettingsCategory category) {
    var l = vm.locales;
    return [
      category.label(l),
      category.description(l),
      ...switch (category) {
        SettingsCategory.account => [
          l.instance,
          l.actualUser,
          l.changePassword,
          l.actualConnectionSettings,
          l.sessions,
        ],
        SettingsCategory.appearance => [l.themeMode, l.colors, l.language],
        SettingsCategory.records => [l.grouping],
        SettingsCategory.upload => [
          l.bitrate,
          l.bitrates,
          l.uploadValidation,
          if (vm.backup != null) ...[
            l.backup,
            l.backupUse,
            l.backupFolder,
            l.backupNames,
          ],
        ],
        SettingsCategory.share => [l.shareSettings, l.shareMyLinks],
        SettingsCategory.devices => [l.confirmationCode],
        SettingsCategory.sync => [l.auditRetention],
        SettingsCategory.ai => [l.aiEnabled, l.aiProcessing],
        SettingsCategory.statistics => [
          l.statisticsEnabled,
          l.statisticsRetentionDays,
          l.statisticsYears,
        ],
        SettingsCategory.storage => [l.storageWarningThreshold],
        SettingsCategory.cache => [l.cacheRemoveTime, l.cacheRemove],
        SettingsCategory.shortcuts => [
          l.shortcutSearch,
          l.shortcutSettings,
          l.shortcutSave,
        ],
        SettingsCategory.info => [l.licenses],
      },
    ];
  }

  Widget _wide(BuildContext context, SettingsViewModel vm) {
    var categories = _found(vm);
    var selected = categories.contains(_selected)
        ? _selected!
        : categories.firstOrNull;
    _showHeader(
      selected?.label(vm.locales),
      navigation: SubNavigation(
        selectedIndex: selected == null ? null : categories.indexOf(selected),
        onDestinationSelected: (index) {
          if (categories[index] != selected) {
            _select(context, categories[index]);
          }
        },
        children: [
          SubNavigation.title(context, vm.locales.settings),
          for (var category in categories)
            NavigationDrawerDestination(
              icon: Icon(category.icon),
              label: SubNavigation.label(category.label(vm.locales)),
            ),
        ],
      ),
    );

    return selected == null
        ? Center(child: Text(vm.locales.noSettingsFound))
        : _page(context, vm, selected);
  }

  Widget _narrow(BuildContext context, SettingsViewModel vm) {
    var categories = _found(vm);
    var shown = categories.contains(_selected);
    _showHeader(shown ? _selected!.label(vm.locales) : null);
    if (shown) {
      return _page(
        context,
        vm,
        _selected!,
        onBack: () => setState(() => _selected = null),
      );
    }

    if (categories.isEmpty) {
      return Center(child: Text(vm.locales.noSettingsFound));
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: WkdSpace.s2),
      children: [
        for (var category in categories)
          ListTile(
            leading: Icon(category.icon),
            title: Text(category.label(vm.locales)),
            subtitle: Text(category.description(vm.locales)),
            trailing: const Icon(Symbols.chevron_right),
            onTap: () => _select(context, category),
          ),
      ],
    );
  }

  /// Settings of the [category]. [onBack] shows a back button above them.
  Widget _page(
    BuildContext context,
    SettingsViewModel vm,
    SettingsCategory category, {
    VoidCallback? onBack,
  }) {
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _contentWidth),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: WkdSpace.s3),
          children: [
            if (onBack != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s2),
                  child: IconButton(
                    onPressed: onBack,
                    tooltip: vm.locales.back,
                    icon: const Icon(Symbols.arrow_back),
                  ),
                ),
              ),
            _content(vm, category),
          ],
        ),
      ),
    );
  }

  Widget _content(SettingsViewModel vm, SettingsCategory category) =>
      switch (category) {
        SettingsCategory.account => SettingsAccount(vm: vm),
        SettingsCategory.appearance => SettingsAppearance(vm: vm.appearance),
        SettingsCategory.records => SettingsRecords(vm: vm.records),
        SettingsCategory.upload => SettingsUpload(vm: vm),
        SettingsCategory.share => SettingsShare(vm: vm),
        SettingsCategory.devices => SettingsDevices(
          vm: vm,
          confirmation: vm.confirmation!,
        ),
        SettingsCategory.sync => SettingsSync(vm: vm.sync),
        SettingsCategory.ai => SettingsAi(vm: vm, status: vm.ai!),
        SettingsCategory.statistics => SettingsStatistics(
          vm: vm,
          status: vm.statistics!,
        ),
        SettingsCategory.storage => SettingsStorage(
          vm: vm,
          status: vm.storage!,
        ),
        SettingsCategory.cache => SettingsCache(vm: vm.cache),
        SettingsCategory.shortcuts => const SettingsShortcuts(),
        SettingsCategory.info => const SettingsInfo(),
      };
}

/// Largest width of the settings of a category (45rem).
const double _contentWidth = WkdSpace.s4 * 45;

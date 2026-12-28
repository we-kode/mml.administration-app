import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/forms/section_dropdown.dart';
import 'package:mml_admin/extensions/app_language.dart';
import 'package:mml_admin/extensions/color_palette.dart';
import 'package:mml_admin/extensions/record_grouping.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/forms/form_section_title.dart';
import 'package:mml_admin/components/common/wkd_switch_tile.dart';
import 'package:mml_admin/components/common/key_hint.dart';
import 'package:mml_admin/components/common/profile_button.dart';
import 'package:mml_admin/components/forms/side_sheet.dart';
import 'package:mml_admin/components/common/storage_warning_banner.dart';
import 'package:mml_admin/components/common/sub_navigation.dart';
import 'package:mml_admin/extensions/settings_category.dart';
import 'package:mml_admin/extensions/theme_mode.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_status.dart';
import 'package:mml_admin/models/statistics/statistics_status.dart';
import 'package:mml_admin/models/storage_status.dart';
import 'package:mml_admin/models/storage_usage.dart';
import 'package:mml_admin/theme/wkd_breakpoint.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/services/ai.dart';
import 'package:mml_admin/services/federation.dart';
import 'package:mml_admin/services/statistics.dart';
import 'package:mml_admin/services/storage.dart';
import 'package:mml_admin/types/app_language.dart';
import 'package:mml_admin/types/color_palette.dart';
import 'package:mml_admin/types/record_grouping.dart';
import 'package:mml_admin/types/settings_category.dart';
import 'package:mml_admin/view_models/settings/settings.dart';
import 'package:mml_admin/view_models/page_header.dart';
import 'package:mml_admin/view_models/side_pane.dart';
import 'package:mml_admin/views/settings/licenses.dart';
import 'package:mml_admin/views/settings/sessions.dart';
import 'package:mml_admin/views/settings/settings_ai.dart';
import 'package:mml_admin/views/settings/settings_compression.dart';
import 'package:mml_admin/views/settings/settings_connection.dart';
import 'package:mml_admin/views/settings/settings_genre_bitrate.dart';
import 'package:mml_admin/views/settings/settings_share.dart';
import 'package:mml_admin/views/settings/settings_upload_validation.dart';
import 'package:mml_admin/views/settings/share_links.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/models/shortcut_keys.dart';

part 'settings_categories.dart';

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

  /// Title of the entry, whose form is shown.
  String? _opened;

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
      body: ChangeNotifierProvider<SettingsViewModel>(
        create: (context) => SettingsViewModel(),
        builder: (context, _) {
          var vm = Provider.of<SettingsViewModel>(context, listen: false);
          return AsyncContent<bool>(
            load: () => vm.init(context),
            builder: (context, result) {
              return ListenableBuilder(
                listenable: Listenable.merge([
                  AiService.getInstance().status,
                  StatisticsService.getInstance().status,
                  StorageService.getInstance().status,
                ]),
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
    if (await _leave(context) && mounted) {
      setState(() => _selected = category);
    }
  }

  /// Closes the shown form. Returns false, if the admin keeps its unsaved
  /// changes.
  Future<bool> _leave(BuildContext context) async =>
      await Provider.of<SidePaneController?>(
        context,
        listen: false,
      )?.leave(context) ??
      true;

  /// Categories the admin may see.
  List<SettingsCategory> _categories(SettingsViewModel vm) => [
    SettingsCategory.account,
    SettingsCategory.appearance,
    if (vm.canViewRecords) SettingsCategory.records,
    if (vm.canChangeCompression || vm.canChangeUploadValidation)
      SettingsCategory.upload,
    if (vm.isShareSupported && (vm.canShare || vm.canChangeShareSettings))
      SettingsCategory.share,
    if (vm.instance != null) SettingsCategory.sync,
    if (AiService.getInstance().status.value != null && vm.canChangeAi)
      SettingsCategory.ai,
    if (StatisticsService.getInstance().status.value != null &&
        vm.canChangeStatistics)
      SettingsCategory.statistics,
    if (StorageService.getInstance().status.value != null &&
        vm.canChangeStorage)
      SettingsCategory.storage,
    SettingsCategory.cache,
    SettingsCategory.shortcuts,
    SettingsCategory.info,
  ];

  /// Categories the admin may see, which match the search.
  List<SettingsCategory> _found(SettingsViewModel vm) => [
    for (var category in _categories(vm))
      if (_query.isEmpty ||
          _keywords(
            vm.locales,
            category,
          ).any((keyword) => keyword.toLowerCase().contains(_query)))
        category,
  ];

  /// Names of the [category] and of its settings, which the search finds.
  List<String> _keywords(AppLocalizations l, SettingsCategory category) => [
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
      SettingsCategory.upload => [l.bitrate, l.bitrates, l.uploadValidation],
      SettingsCategory.share => [l.shareSettings, l.shareMyLinks],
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
            ..._content(context, vm, category),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    SettingsViewModel vm,
    SettingsCategory category,
  ) {
    return switch (category) {
      SettingsCategory.account => _account(context, vm),
      SettingsCategory.appearance => _appearance(context, vm),
      SettingsCategory.records => _records(context, vm),
      SettingsCategory.upload => _upload(context, vm),
      SettingsCategory.share => _share(context, vm),
      SettingsCategory.sync => _sync(vm),
      SettingsCategory.ai => _ai(
        context,
        vm,
        AiService.getInstance().status.value!,
      ),
      SettingsCategory.statistics => _statistics(
        vm,
        StatisticsService.getInstance().status.value!,
      ),
      SettingsCategory.storage => _storage(
        context,
        vm,
        StorageService.getInstance().status.value!,
      ),
      SettingsCategory.cache => _cache(vm),
      SettingsCategory.shortcuts => _shortcuts(context, vm),
      SettingsCategory.info => _info(context, vm),
    };
  }

  /// Opens the [form] in the side pane next to the settings.
  /// Shows the [form] of the entry with the [title], which is marked while
  /// its form is shown.
  Future<void> _open(BuildContext context, String title, Widget form) async {
    var pane = Provider.of<SidePaneController?>(context, listen: false);
    var previous = _opened;
    setState(() => _opened = title);
    await showSideSheet<void>(
      context: context,
      reopen: true,
      builder: (_) => form,
    );
    if (mounted && _opened == title) {
      // The previous form stays, if its changes were not discarded.
      setState(() => _opened = (pane?.isOpen ?? false) ? previous : null);
    }
  }
}

/// Largest width of the settings of a category (45rem).
const double _contentWidth = WkdSpace.s4 * 45;

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/types/settings/settings_category.dart';

/// Icon, name and short description of a [SettingsCategory].
extension SettingsCategoryDisplay on SettingsCategory {
  /// Icon of the category.
  IconData get icon => switch (this) {
    SettingsCategory.account => Symbols.person,
    SettingsCategory.appearance => Symbols.palette,
    SettingsCategory.records => Symbols.library_music,
    SettingsCategory.upload => Symbols.upload,
    SettingsCategory.share => Symbols.share,
    SettingsCategory.devices => Symbols.phone_android,
    SettingsCategory.sync => Symbols.sync,
    SettingsCategory.ai => Symbols.auto_awesome,
    SettingsCategory.statistics => Symbols.monitoring,
    SettingsCategory.storage => Symbols.hard_drive,
    SettingsCategory.cache => Symbols.cached,
    SettingsCategory.shortcuts => Symbols.keyboard,
    SettingsCategory.info => Symbols.info,
  };

  /// Returns the translated name of the category.
  String label(AppLocalizations locales) => switch (this) {
    SettingsCategory.account => locales.settingsAccount,
    SettingsCategory.appearance => locales.settingsAppearance,
    SettingsCategory.records => locales.records,
    SettingsCategory.upload => locales.uploadSettings,
    SettingsCategory.share => locales.share,
    SettingsCategory.devices => locales.devices,
    SettingsCategory.sync => locales.sync,
    SettingsCategory.ai => locales.aiNavigation,
    SettingsCategory.statistics => locales.statistics,
    SettingsCategory.storage => locales.storage,
    SettingsCategory.cache => locales.cacheSettings,
    SettingsCategory.shortcuts => locales.shortcuts,
    SettingsCategory.info => locales.info,
  };

  /// Returns the translated short description of the category.
  String description(AppLocalizations locales) => switch (this) {
    SettingsCategory.account => locales.settingsAccountInfo,
    SettingsCategory.appearance => locales.settingsAppearanceInfo,
    SettingsCategory.records => locales.settingsRecordsInfo,
    SettingsCategory.upload => locales.settingsUploadInfo,
    SettingsCategory.share => locales.settingsShareInfo,
    SettingsCategory.devices => locales.settingsDevicesInfo,
    SettingsCategory.sync => locales.settingsSyncInfo,
    SettingsCategory.ai => locales.settingsAiInfo,
    SettingsCategory.statistics => locales.settingsStatisticsInfo,
    SettingsCategory.storage => locales.settingsStorageInfo,
    SettingsCategory.cache => locales.settingsCacheInfo,
    SettingsCategory.shortcuts => locales.shortcutsInfo,
    SettingsCategory.info => locales.settingsInfo,
  };
}

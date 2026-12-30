import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/services/account/auth.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/ai_status.dart';
import 'package:mml_admin/models/backup/backup_status.dart';
import 'package:mml_admin/models/statistics/statistics_status.dart';
import 'package:mml_admin/models/settings/storage_status.dart';
import 'package:mml_admin/models/users/user.dart';
import 'package:mml_admin/route_arguments/change_password.dart';
import 'package:mml_admin/services/ai/ai.dart';
import 'package:mml_admin/services/backup/backup.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/services/share/share.dart';
import 'package:mml_admin/services/statistics/statistics.dart';
import 'package:mml_admin/services/settings/registration_settings.dart';
import 'package:mml_admin/services/settings/storage.dart';
import 'package:mml_admin/types/clients/client_confirmation.dart';
import 'package:mml_admin/services/federation/sync.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/types/settings/settings_category.dart';
import 'package:mml_admin/view_models/account/change_password.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';
import 'package:mml_admin/view_models/settings/settings_appearance.dart';
import 'package:mml_admin/view_models/settings/settings_backup.dart';
import 'package:mml_admin/view_models/settings/settings_cache.dart';
import 'package:mml_admin/view_models/settings/settings_records.dart';
import 'package:mml_admin/view_models/settings/settings_sync.dart';

/// View model for the settings screen.
class SettingsViewModel extends ChangeNotifier with DisposableNotifier {
  /// Route for the settings screen.
  static String route = '/settings';

  final StorageService _storageService = StorageService.getInstance();
  final BackupService _backupService = BackupService.getInstance();
  final AiService _aiService = AiService.getInstance();
  final StatisticsService _statisticsService = StatisticsService.getInstance();
  final RegistrationSettingsService _registrationSettings =
      RegistrationSettingsService.getInstance();

  final PermissionService _permissions = PermissionService.getInstance();

  /// States of the server, which decide on the shown settings.
  late final Listenable _statuses = Listenable.merge([
    _aiService.status,
    _statisticsService.status,
    _storageService.status,
    _backupService.status,
    _registrationSettings.confirmation,
  ]);

  /// View model of the appearance.
  final SettingsAppearanceViewModel appearance = SettingsAppearanceViewModel();

  /// View model of the settings of the records list.
  final SettingsRecordsViewModel records = SettingsRecordsViewModel();

  /// View model of the settings of the synchronization.
  final SettingsSyncViewModel sync = SettingsSyncViewModel();

  /// View model of the backup.
  final SettingsBackupViewModel backupSettings = SettingsBackupViewModel();

  /// View model of the image cache.
  final SettingsCacheViewModel cache = SettingsCacheViewModel();

  /// Initializes the view model.
  SettingsViewModel() {
    _statuses.addListener(notifyListeners);
  }

  @override
  void dispose() {
    _statuses.removeListener(notifyListeners);
    for (var vm in [records, sync, backupSettings, cache]) {
      vm.dispose();
    }
    super.dispose();
  }

  /// State of the AI or null, if the server does not support it or the admin
  /// may not change its settings.
  AiStatus? get ai => canChangeAi ? _aiService.status.value : null;

  /// State of the statistics or null, if the server does not support them or
  /// the admin may not change their settings.
  StatisticsStatus? get statistics =>
      canChangeStatistics ? _statisticsService.status.value : null;

  /// State of the storages or null, if the server does not support it or the
  /// admin may not change its settings.
  StorageStatus? get storage =>
      canChangeStorage ? _storageService.status.value : null;

  /// State of the backup or null, if the server does not support it or the
  /// admin may not change its settings.
  BackupStatus? get backup =>
      canChangeBackup ? _backupService.status.value : null;

  /// Categories the admin may see.
  List<SettingsCategory> get categories => [
    SettingsCategory.account,
    SettingsCategory.appearance,
    if (canViewRecords) SettingsCategory.records,
    if (canChangeCompression || canChangeUploadValidation || backup != null)
      SettingsCategory.upload,
    if (isShareSupported && (canShare || canChangeShareSettings))
      SettingsCategory.share,
    if (confirmation != null) SettingsCategory.devices,
    if (instance != null) SettingsCategory.sync,
    if (ai != null) SettingsCategory.ai,
    if (statistics != null) SettingsCategory.statistics,
    if (storage != null) SettingsCategory.storage,
    SettingsCategory.cache,
    SettingsCategory.shortcuts,
    SettingsCategory.info,
  ];

  /// Whether the connection settings for devices are shown.
  bool get canShowConnection => _permissions.can([Permissions.clientsRegister]);

  /// Whether the compression can be changed.
  bool get canChangeCompression =>
      _permissions.can([Permissions.settingsCompression]);

  /// Whether the upload validation can be changed.
  bool get canChangeUploadValidation =>
      _permissions.can([Permissions.settingsUploadValidation]);

  /// Whether records can be shared.
  bool get canShare => _permissions.can([Permissions.shareCreate]);

  /// Whether the share settings can be changed.
  bool get canChangeShareSettings =>
      _permissions.can([Permissions.settingsShare]);

  /// Whether the AI settings can be changed.
  bool get canChangeAi => _permissions.can([Permissions.settingsAi]);

  /// Whether the statistics settings can be changed.
  bool get canChangeStatistics =>
      _permissions.can([Permissions.settingsStatistics]);

  /// Whether the storage settings can be changed.
  bool get canChangeStorage => _permissions.can([Permissions.settingsStorage]);

  /// Whether the backup settings can be changed.
  bool get canChangeBackup => _permissions.can([Permissions.settingsBackup]);

  /// Whether the admin may change the registration of devices.
  bool get canChangeRegistration =>
      _permissions.can([Permissions.settingsRegistration]);

  /// How the code of a new device is confirmed, or null, if the admin may not
  /// change it or the server does not support it.
  ClientConfirmation? get confirmation =>
      canChangeRegistration ? _registrationSettings.confirmation.value : null;

  /// Whether the records list is shown.
  bool get canViewRecords => _permissions.can([Permissions.recordsView]);

  final AuthService _authService = AuthService.getInstance();

  /// Signed in user or null, if it could not be loaded.
  User? user;

  /// The running instance or null, if the server does not support the
  /// synchronization.
  String? instance = '';

  /// Whether the server supports share links.
  bool isShareSupported = true;

  /// Locales of the application.
  late AppLocalizations locales;

  /// version of the running app.
  static String version = '';

  /// Initialize the settings view model.
  Future<bool> init(BuildContext context) async {
    return Future<bool>.microtask(() async {
      if (!context.mounted) {
        return false;
      }
      locales = AppLocalizations.of(context)!;
      await records.load();
      try {
        user = await _authService.getUserInfo();
        isShareSupported = await ShareService.getInstance().isSupported();
        instance = await SyncService.getInstance().get();
        await sync.load();
        if (canChangeStorage) {
          await _storageService.refresh();
        }
        if (canChangeRegistration) {
          await _registrationSettings.refresh();
        }
        if (canChangeBackup) {
          await _backupService.refresh();
        }
      } catch (e) {
        // Catch all errors and do nothing, since handled by api service!
      }
      return true;
    });
  }

  /// Redirects the logged in [user] to the [ChangePasswordScreen].
  Future changePassword() async {
    await RouterService.getInstance().navigatorKey.currentState!.pushNamed(
      ChangePasswordViewModel.route,
      arguments: ChangePasswordArguments(user!, isManualTriggered: true),
    );
  }

  /// Sets the storage usage in [percent] from which the admin is warned.
  Future<void> updateStorageThreshold(int percent) =>
      _try(() => _storageService.setThreshold(percent));

  /// Saves the statistics setting [key] with [value].
  Future<void> updateStatisticsSetting(String key, Object value) =>
      _try(() => _statisticsService.saveSetting(key, value));

  /// Switches the AI features of the server on or off.
  Future<void> updateAiEnabled(bool enabled) =>
      _try(() => _aiService.setEnabled(enabled));

  /// Changes how the code of a new device is confirmed.
  Future<void> updateConfirmation(ClientConfirmation value) =>
      _try(() => _registrationSettings.setConfirmation(value));

  // Errors are shown by the api service.
  Future<void> _try(Future<void> Function() change) async {
    try {
      await change();
    } catch (_) {}
  }
}

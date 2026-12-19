import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/delete_dialog.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';
import 'package:mml_admin/models/user.dart';
import 'package:mml_admin/route_arguments/change_password.dart';
import 'package:mml_admin/services/appearance.dart';
import 'package:mml_admin/services/federation.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/share.dart';
import 'package:mml_admin/services/statistics.dart';
import 'package:mml_admin/services/storage.dart';
import 'package:mml_admin/services/sync.dart';
import 'package:mml_admin/services/user.dart';
import 'package:mml_admin/types/color_palette.dart';
import 'package:mml_admin/types/permissions.dart';
import 'package:mml_admin/view_models/change_password.dart';

/// View model for the settings screen.
class SettingsViewModel extends ChangeNotifier {
  /// Route for the settings screen.
  static String route = '/settings';

  final FederationService _federationService = FederationService.getInstance();
  final StorageService _storageService = StorageService.getInstance();

  final PermissionService _permissions = PermissionService.getInstance();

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

  /// Whether the federation settings can be changed.
  bool get canChangeFederation =>
      _permissions.can([Permissions.settingsFederation]);

  /// Whether the AI settings can be changed.
  bool get canChangeAi => _permissions.can([Permissions.settingsAi]);

  /// Whether the statistics settings can be changed.
  bool get canChangeStatistics =>
      _permissions.can([Permissions.settingsStatistics]);

  /// Whether the storage settings can be changed.
  bool get canChangeStorage => _permissions.can([Permissions.settingsStorage]);

  /// [UserService] used to load data of the current user.
  final UserService _userService = UserService.getInstance();

  /// [MessengerService] used to show messages in the app snackbar.
  final MessengerService _messengerService = MessengerService.getInstance();

  /// Service of the theme mode, color palette and language of the app.
  final AppearanceService appearance = AppearanceService.getInstance();

  /// Cache manager for the app images.
  final ImageCacheManager cacheManager = ImageCacheManager();

  /// Current user
  late User? user;

  String? instance = '';

  /// Whether the server supports share links.
  bool isShareSupported = true;

  /// Days the audit log of the synchronization is kept, 0 keeps it until it
  /// is deleted manually.
  int auditRetentionDays = AuditRetention.defaultDays;

  /// Current build context.
  late BuildContext _context;

  /// Locales of the application.
  late AppLocalizations locales;

  /// version of the running app.
  static String version = '';

  /// Initialize the settings view model.
  Future<bool> init(BuildContext context) async {
    return Future<bool>.microtask(() async {
      _context = context;
      if (!_context.mounted) {
        return false;
      }
      locales = AppLocalizations.of(_context)!;
      try {
        user = await _userService.getUserInfo();
        isShareSupported = await ShareService.getInstance().isSupported();
        instance = await SyncService.getInstance().get();
        auditRetentionDays = await _federationService.getAuditRetention();
        if (_permissions.can([Permissions.settingsStorage])) {
          await _storageService.refresh();
        }
      } catch (e) {
        // Catch all errors and do nothing, since handled by api service!
      }
      return true;
    });
  }

  /// Color palettes the user can choose on this device.
  List<ColorPalette> get palettes => ColorPalette.values
      .where(
        (palette) =>
            palette != ColorPalette.system || appearance.systemColorsAvailable,
      )
      .toList();

  /// Chosen color palette or WeKoDe, if the chosen one is not available on
  /// this device.
  ColorPalette get palette => palettes.contains(appearance.palette)
      ? appearance.palette
      : ColorPalette.wekode;

  /// Width of the dropdowns of the settings.
  static const double dropdownWidth = 200;

  /// Height of the dropdowns and buttons of the settings.
  static const double controlHeight = 48;

  /// Outlined decoration of the dropdowns of the settings, which are
  /// [controlHeight] high on all platforms.
  static const InputDecorationTheme dropdownDecoration = InputDecorationTheme(
    isDense: true,
    isCollapsed: true,
    border: OutlineInputBorder(),
    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  );

  /// Icon and font size of the mode buttons, from which their height is
  /// computed.
  static const double _modeButtonFontSize = 20;

  /// Style of the mode buttons, which are [controlHeight] high on all
  /// platforms.
  static const ButtonStyle modeButtonStyle = ButtonStyle(
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    textStyle: WidgetStatePropertyAll(TextStyle(fontSize: _modeButtonFontSize)),
    iconSize: WidgetStatePropertyAll(_modeButtonFontSize),
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(
        horizontal: 12,
        vertical: (controlHeight - _modeButtonFontSize) / 2,
      ),
    ),
  );

  /// Redirects the logged in [user] to the [ChangePasswordScreen].
  Future changePassword() async {
    await RouterService.getInstance().navigatorKey.currentState!.pushNamed(
      ChangePasswordViewModel.route,
      arguments: ChangePasswordArguments(user!, isManualTriggered: true),
    );
  }

  /// Sets the cache limit to [value] and notifies listeners.
  Future<void> updateCacheLimits({int? duration = 0}) async {
    cacheManager.updateLimits(maxCacheTime: duration);
    notifyListeners();
  }

  /// Sets the days the audit log of the synchronization is kept to [days].
  Future<void> updateAuditRetention(int days) async {
    try {
      await _federationService.setAuditRetention(days);
      auditRetentionDays = days;
    } catch (e) {
      // Catch all errors and do nothing, since handled by api service!
    }
    notifyListeners();
  }

  /// Sets the storage usage in [percent] from which the admin is warned.
  Future<void> updateStorageThreshold(int percent) async {
    try {
      await _storageService.setThreshold(percent);
    } catch (e) {
      // Catch all errors and do nothing, since handled by api service!
    }
  }

  /// Saves the statistics setting [key] with [value].
  Future<void> updateStatisticsSetting(String key, Object value) async {
    try {
      await StatisticsService.getInstance().saveSetting(key, value);
    } catch (e) {
      // Catch all errors and do nothing, since handled by api service!
    }
  }

  /// Clears the cache of the app.
  Future<void> clearCache() async {
    var shouldDelete = await showDeleteDialog(_context);

    if (!shouldDelete) {
      return;
    }

    try {
      await cacheManager.clearCache();
      _messengerService.showMessage(_messengerService.cacheCleared);
    } catch (e) {
      _messengerService.showMessage(_messengerService.cacheClearedFailed);
    }
  }
}

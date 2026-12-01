import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/delete_dialog.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';
import 'package:mml_admin/models/user.dart';
import 'package:mml_admin/route_arguments/change_password.dart';
import 'package:mml_admin/services/federation.dart';
import 'package:mml_admin/services/sync.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/share.dart';
import 'package:mml_admin/services/storage.dart';
import 'package:mml_admin/services/user.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/view_models/change_password.dart';

/// View model for the settings screen.
class SettingsViewModel extends ChangeNotifier {
  /// Route for the settings screen.
  static String route = '/settings';

  /// [UserService] used to load data of the current user.
  final UserService _userService = UserService.getInstance();

  /// [MessengerService] used to show messages in the app snackbar.
  final MessengerService _messengerService = MessengerService.getInstance();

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
        auditRetentionDays = await FederationService.getInstance()
            .getAuditRetention();
        await StorageService.getInstance().refresh();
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

  /// Sets the cache limit to [value] and notifies listeners.
  Future<void> updateCacheLimits({int? duration = 0}) async {
    cacheManager.updateLimits(maxCacheTime: duration);
    notifyListeners();
  }

  /// Sets the days the audit log of the synchronization is kept to [days].
  Future<void> updateAuditRetention(int days) async {
    try {
      await FederationService.getInstance().setAuditRetention(days);
      auditRetentionDays = days;
    } catch (e) {
      // Catch all errors and do nothing, since handled by api service!
    }
    notifyListeners();
  }

  /// Sets the storage usage in [percent] from which the admin is warned.
  Future<void> updateStorageThreshold(int percent) async {
    try {
      await StorageService.getInstance().setThreshold(percent);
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

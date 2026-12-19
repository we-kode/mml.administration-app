import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service that handles data of the secure storage for the app.
class SecureStorageService {
  /// Instance of the secure storage service.
  static final SecureStorageService _instance = SecureStorageService._();

  /// Instance of the secure storage plugin to access the data from the
  /// secure storage.
  final _storage = const FlutterSecureStorage(
    wOptions: WindowsOptions(useBackwardCompatibility: true),
  );

  /// Namespace that separates the persisted data of builds sharing one
  /// storage location, set with `--dart-define=MML_STORAGE_NAMESPACE=<name>`.
  static const String namespace = String.fromEnvironment(
    'MML_STORAGE_NAMESPACE',
  );

  /// Key under which the app key is persisted.
  static const String appKeyStorageKey = 'appKey';

  /// Key under which the client id is persisted.
  static const String clientIdStorageKey = 'clientId';

  /// Key under which the servername is persisted.
  static const String serverNameStorageKey = 'serverName';

  /// Key under which the access token is persisted.
  static const String accessTokenStorageKey = 'a';

  /// Key under which the expiry of the access token is persisted.
  static const String accessTokenExpiresStorageKey = 'ae';

  /// Key under which the refresh token is persisted.
  static const String refreshTokenStorageKey = 'r';

  /// Key under which the hierarchical folder view flag is stored.
  static const String folderViewStorageKey = 'isFolderView';

  /// Key under which the cache remove time is stored.
  static const String cacheDurationStorageKey = 'cacheDuration';

  /// Key under which the default validity in hours of share links is stored.
  static const String shareValidForHoursStorageKey = 'shareValidForHours';

  /// Key under which the default single use flag of share links is stored.
  static const String shareSingleUseStorageKey = 'shareSingleUse';

  /// Key under which the default allow listening flag of share links is
  /// stored.
  static const String shareAllowListeningStorageKey = 'shareAllowListening';

  /// Key under which the flag is stored, that share links are created with
  /// the defaults without asking.
  static const String shareUseDefaultsStorageKey = 'shareUseDefaults';

  /// Key under which the theme mode chosen by the user is stored.
  static const String themeModeStorageKey = 'themeMode';

  /// Key under which the color palette chosen by the user is stored.
  static const String colorPaletteStorageKey = 'colorPalette';

  /// Key under which the language chosen by the user is stored.
  static const String languageStorageKey = 'language';

  /// Keys of the personal settings of the admin, which are stored on the
  /// server, too.
  static const List<String> personalSettingKeys = [
    themeModeStorageKey,
    colorPaletteStorageKey,
    languageStorageKey,
    folderViewStorageKey,
    cacheDurationStorageKey,
    shareValidForHoursStorageKey,
    shareSingleUseStorageKey,
    shareAllowListeningStorageKey,
    shareUseDefaultsStorageKey,
  ];

  /// Called after a personal setting of [personalSettingKeys] was changed.
  static VoidCallback? onPersonalSettingChanged;

  /// Private constructor of the service.
  SecureStorageService._();

  /// Returns the singleton instance of the [SecureStorageService].
  static SecureStorageService getInstance() {
    return _instance;
  }

  /// Returns the given [key] within the configured [namespace].
  static String namespaced(String key) =>
      namespace.isEmpty ? key : '$namespace.$key';

  /// Returns the value persisted under the given [key].
  Future<String?> get(String key) async {
    return await _storage.read(key: namespaced(key));
  }

  /// Returns a boolean, that indicates whether a value is persisted under
  /// the given [key] or not.
  Future<bool> has(String key) async {
    return (await get(key)) != null;
  }

  /// Stores the [value] under the given [key].
  Future<void> set(String key, String? value) async {
    await _storage.write(key: namespaced(key), value: value);
    if (personalSettingKeys.contains(key)) {
      onPersonalSettingChanged?.call();
    }
  }

  /// Deletes the value under the given [key] from the secure storage.
  Future<void> delete(String key) async {
    await _storage.delete(key: namespaced(key));
  }
}

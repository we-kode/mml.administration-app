import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mml_admin/types/common/storage_key.dart';

/// Service that handles data of the secure storage for the app.
class SecureStorageService {
  /// Instance of the secure storage service.
  static final SecureStorageService _instance = SecureStorageService._();

  /// Instance of the secure storage plugin to access the data from the
  /// secure storage.
  final _storage = const FlutterSecureStorage(
    wOptions: WindowsOptions(useBackwardCompatibility: true),
  );

  // Listeners hear of a change while it is stored, so they can tell their own
  // changes from those of others.
  final StreamController<StorageKey> _changes = StreamController.broadcast(
    sync: true,
  );

  /// Namespace that separates the persisted data of builds sharing one
  /// storage location, set with `--dart-define=MML_STORAGE_NAMESPACE=<name>`.
  static const String namespace = String.fromEnvironment(
    'MML_STORAGE_NAMESPACE',
  );

  /// Private constructor of the service.
  SecureStorageService._();

  /// Returns the singleton instance of the [SecureStorageService].
  static SecureStorageService getInstance() {
    return _instance;
  }

  /// Keys, whose values were stored or deleted.
  Stream<StorageKey> get changes => _changes.stream;

  /// Returns the given [key] within the configured [namespace].
  static String namespaced(String key) =>
      namespace.isEmpty ? key : '$namespace.$key';

  /// Returns the value persisted under the given [key].
  Future<String?> get(StorageKey key) async {
    return await _storage.read(key: namespaced(key.key));
  }

  /// Returns a boolean, that indicates whether a value is persisted under
  /// the given [key] or not.
  Future<bool> has(StorageKey key) async {
    return (await get(key)) != null;
  }

  /// Stores the [value] under the given [key].
  Future<void> set(StorageKey key, String? value) async {
    await _storage.write(key: namespaced(key.key), value: value);
    _changes.add(key);
  }

  /// Returns whether the setting stored under the [key] is switched on; the
  /// [fallback], if it was never stored.
  Future<bool> getFlag(StorageKey key, {bool fallback = false}) async {
    final value = await get(key);
    return value == null ? fallback : value.toLowerCase() == 'true';
  }

  /// Stores whether the setting under the [key] is switched on.
  Future<void> setFlag(StorageKey key, bool value) =>
      set(key, value.toString());

  /// Deletes the value under the given [key] from the secure storage.
  Future<void> delete(StorageKey key) async {
    await _storage.delete(key: namespaced(key.key));
    _changes.add(key);
  }
}

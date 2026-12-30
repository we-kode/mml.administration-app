import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/services/common/secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('keys are unchanged without a storage namespace', () async {
    FlutterSecureStorage.setMockInitialValues({'serverName': 'existing'});
    var storage = SecureStorageService.getInstance();

    expect(SecureStorageService.namespace, isEmpty);
    expect(SecureStorageService.namespaced('a'), 'a');
    expect(await storage.get(StorageKey.serverName), 'existing');

    await storage.set(StorageKey.accessToken, 'token');
    expect(await const FlutterSecureStorage().read(key: 'a'), 'token');
  });

  test('the stored names of the keys stay those of older versions', () {
    expect(
      {for (var key in StorageKey.values) key.name: key.key},
      {
        'appKey': 'appKey',
        'clientId': 'clientId',
        'serverName': 'serverName',
        'accessToken': 'a',
        'accessTokenExpires': 'ae',
        'refreshToken': 'r',
        'taggingFolder': 'taggingFolder',
        'folderView': 'isFolderView',
        'recordGrouping': 'recordGrouping',
        'groupAlbumFirst': 'groupAlbumFirst',
        'cacheDuration': 'cacheDuration',
        'shareValidForHours': 'shareValidForHours',
        'shareSingleUse': 'shareSingleUse',
        'shareAllowListening': 'shareAllowListening',
        'shareUseDefaults': 'shareUseDefaults',
        'themeMode': 'themeMode',
        'colorPalette': 'colorPalette',
        'language': 'language',
      },
    );
    expect(
      StorageKey.values.where((key) => key.personal).map((key) => key.key),
      containsAll([
        'themeMode',
        'colorPalette',
        'language',
        'isFolderView',
        'recordGrouping',
        'groupAlbumFirst',
        'cacheDuration',
        'shareValidForHours',
        'shareSingleUse',
        'shareAllowListening',
        'shareUseDefaults',
      ]),
    );
  });

  test('tells the changed keys', () async {
    FlutterSecureStorage.setMockInitialValues({});
    var storage = SecureStorageService.getInstance();
    var changed = <StorageKey>[];
    var subscription = storage.changes.listen(changed.add);

    await storage.set(StorageKey.themeMode, 'dark');
    await storage.delete(StorageKey.themeMode);

    expect(changed, [StorageKey.themeMode, StorageKey.themeMode]);
    await subscription.cancel();
  });

  test('reads a setting never stored as its fallback', () async {
    FlutterSecureStorage.setMockInitialValues({'shareSingleUse': 'False'});
    var storage = SecureStorageService.getInstance();

    expect(await storage.getFlag(StorageKey.shareSingleUse), isFalse);
    expect(await storage.getFlag(StorageKey.shareUseDefaults), isFalse);
    expect(
      await storage.getFlag(StorageKey.shareUseDefaults, fallback: true),
      isTrue,
    );

    await storage.setFlag(StorageKey.shareUseDefaults, true);
    expect(await storage.get(StorageKey.shareUseDefaults), 'true');
  });
}

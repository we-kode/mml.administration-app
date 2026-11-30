import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/services/secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('keys are unchanged without a storage namespace', () async {
    FlutterSecureStorage.setMockInitialValues({'serverName': 'existing'});
    var storage = SecureStorageService.getInstance();

    expect(SecureStorageService.namespace, isEmpty);
    expect(SecureStorageService.namespaced('a'), 'a');
    expect(
      await storage.get(SecureStorageService.serverNameStorageKey),
      'existing',
    );

    await storage.set(SecureStorageService.accessTokenStorageKey, 'token');
    expect(await const FlutterSecureStorage().read(key: 'a'), 'token');
  });
}

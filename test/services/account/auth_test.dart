import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/services/account/auth.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('concurrent token refreshes share one request', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final service = AuthService.getInstance();

    final first = service.refreshToken();
    final second = service.refreshToken();
    expect(identical(first, second), isTrue);

    await first.catchError((_) {});
    expect(
      identical(service.refreshToken()..catchError((_) {}), first),
      isFalse,
    );
  });

  test('device info contains os and version but no device name', () async {
    PackageInfo.setMockInitialValues(
      appName: 'mml_admin',
      packageName: 'de.wekode.mml_admin',
      version: '4.1.0',
      buildNumber: '1',
      buildSignature: '',
    );

    var info = await AuthService.deviceInfo();

    expect(info, contains('(${Platform.operatingSystem}) · 4.1.0'));
    expect(info, isNot(contains(Platform.localHostname)));
  });
}

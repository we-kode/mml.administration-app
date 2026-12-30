import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/services/settings/app_update.dart';

void main() {
  late HttpServer server;
  late Uri uri;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    uri = Uri.parse('http://${server.address.host}:${server.port}');
    server.listen((request) async {
      if (request.uri.path == '/broken') {
        request.response.contentLength = 10;
        request.response.add([1, 2, 3]);
        await request.response.flush();
        await server.close(force: true);
        return;
      }
      if (request.uri.path == '/installer') {
        request.response.add([1, 2, 3]);
      } else {
        request.response.statusCode = HttpStatus.notFound;
      }
      await request.response.close();
    });
  });

  tearDown(() => server.close(force: true));

  test('downloads the installer into its own temporary folder', () async {
    final file = await AppUpdateService.getInstance().download(
      uri.resolve('/installer'),
      'mml_admin-1.2.0.msix',
    );
    addTearDown(() => file.parent.delete(recursive: true));

    expect(await file.readAsBytes(), [1, 2, 3]);
    expect(file.parent.path, isNot(Directory.systemTemp.path));
    expect(file.parent.path, contains('mml_update_'));
  });

  test('returns a path the file manager of the platform can open', () async {
    final file = await AppUpdateService.getInstance().download(
      uri.resolve('/installer'),
      'mml_admin-1.2.0.msix',
    );
    addTearDown(() => file.parent.delete(recursive: true));

    expect(
      file.path,
      '${file.parent.path}${Platform.pathSeparator}mml_admin-1.2.0.msix',
    );
  });

  int updateFolders() => Directory.systemTemp
      .listSync()
      .where((e) => e.path.contains('mml_update_'))
      .length;

  test('keeps nothing when the server rejects the download', () async {
    final before = updateFolders();

    await expectLater(
      AppUpdateService.getInstance().download(
        uri.resolve('/missing'),
        'mml_admin-1.2.0.msix',
      ),
      throwsA(isA<HttpException>()),
    );

    expect(updateFolders(), before);
  });

  test('keeps no partial file when the connection breaks', () async {
    const fileName = 'mml_admin-broken.msix';
    final partial = File('${Directory.systemTemp.path}/$fileName');
    addTearDown(() async {
      if (await partial.exists()) await partial.delete();
    });
    final before = updateFolders();

    await expectLater(
      AppUpdateService.getInstance().download(uri.resolve('/broken'), fileName),
      throwsA(anything),
    );

    expect(updateFolders(), before);
    expect(await partial.exists(), isFalse);
  });

  group('windows msix update', () {
    test('reads the package name of an msix-installed executable', () {
      expect(
        AppUpdateService.packageName(
          r'C:\Program Files\WindowsApps\de.wekode.mml_1.2.0.0_x64__abc123xyz\mml_admin.exe',
        ),
        'de.wekode.mml',
      );
    });

    test('returns no package name for an unpackaged executable', () {
      expect(
        AppUpdateService.packageName(r'C:\Tools\mml_admin\mml_admin.exe'),
        isNull,
      );
      expect(
        AppUpdateService.packageName(r'C:\Program Files\WindowsApps\x.exe'),
        isNull,
      );
      expect(
        AppUpdateService.packageName(
          r'C:\Program Files\WindowsApps\mml_admin\mml_admin.exe',
        ),
        isNull,
      );
    });

    test('quotes straight and typographic single quotes', () {
      expect(
        AppUpdateService.quote(r"C:\Users\O'Brien\Down’load‘s\a‚b‛.msix"),
        r"'C:\Users\O''Brien\Down’’load‘‘s\a‚‚b‛‛.msix'",
      );
    });

    test('installs the msix in a normal PowerShell call', () {
      expect(
        AppUpdateService.installArguments(r"C:\Users\O'Brien\mml’s.msix"),
        [
          '-NoProfile',
          '-NonInteractive',
          '-Command',
          r"Add-AppxPackage -Path 'C:\Users\O''Brien\mml’’s.msix' "
              '-ForceApplicationShutdown',
        ],
      );
    });

    test('restarts the app only after an update', () {
      expect(AppUpdateService.restartFlags, 11);
    });

    test('uses full executable paths within the system root', () {
      final paths = AppUpdateService.executables({'SystemRoot': r'D:\Win'});
      expect(
        paths.powershell,
        r'D:\Win\System32\WindowsPowerShell\v1.0\powershell.exe',
      );
      expect(paths.explorer, r'D:\Win\explorer.exe');
      expect(
        AppUpdateService.executables({}).explorer,
        r'C:\Windows\explorer.exe',
      );
    });

    group('run', () {
      test('succeeds when the process exits with zero', () async {
        final process = _FakeProcess()..exit.complete(0);
        expect(
          await AppUpdateService.run('ps', [], start: (_, _) async => process),
          isTrue,
        );
      });

      test('fails when the process exits with an error', () async {
        final process = _FakeProcess()..exit.complete(1);
        expect(
          await AppUpdateService.run('ps', [], start: (_, _) async => process),
          isFalse,
        );
      });

      test('kills the process and fails after the timeout', () async {
        final process = _FakeProcess();
        expect(
          await AppUpdateService.run(
            'ps',
            [],
            timeout: const Duration(milliseconds: 10),
            start: (_, _) async => process,
          ),
          isFalse,
        );
        expect(process.killed, isTrue);
      });

      test('fails when the process cannot be started', () async {
        expect(
          await AppUpdateService.run(
            'ps',
            [],
            start: (_, _) => throw const ProcessException('ps', []),
          ),
          isFalse,
        );
      });
    });

    group('download location', () {
      late Directory profile;
      const packaged =
          r'C:\Program Files\WindowsApps\de.wekode.mml_1.2.0.0_x64__abc123xyz\mml_admin.exe';

      setUp(() async => profile = await Directory.systemTemp.createTemp());
      tearDown(() => profile.delete(recursive: true));

      test('uses the downloads of the user for a packaged app', () async {
        final downloads = await Directory(
          '${profile.path}${Platform.pathSeparator}Downloads',
        ).create();

        expect(
          AppUpdateService.downloadLocation(packaged, {
            'USERPROFILE': profile.path,
          }).path,
          downloads.path,
        );
      });

      test('uses the temporary directory without downloads folder', () {
        expect(
          AppUpdateService.downloadLocation(packaged, {
            'USERPROFILE': profile.path,
          }).path,
          Directory.systemTemp.path,
        );
        expect(
          AppUpdateService.downloadLocation(packaged, {}).path,
          Directory.systemTemp.path,
        );
      });

      test('uses the temporary directory for an unpackaged app', () async {
        await Directory(
          '${profile.path}${Platform.pathSeparator}Downloads',
        ).create();

        expect(
          AppUpdateService.downloadLocation(r'C:\Tools\mml_admin.exe', {
            'USERPROFILE': profile.path,
          }).path,
          Directory.systemTemp.path,
        );
      });
    });
  });

  test('deletes only leftover update folders', () async {
    final location = await Directory.systemTemp.createTemp();
    addTearDown(() => location.delete(recursive: true));
    String child(String name) =>
        '${location.path}${Platform.pathSeparator}$name';
    final leftover = await Directory(child('mml_update_123')).create();
    await File(
      '${leftover.path}${Platform.pathSeparator}mml_admin.msix',
    ).writeAsBytes([1]);
    final other = await Directory(child('other')).create();
    final file = await File(child('mml_update_file')).create();

    await AppUpdateService.deleteUpdateFolders([
      location,
      Directory(child('missing')),
    ]);

    expect(await leftover.exists(), isFalse);
    expect(await other.exists(), isTrue);
    expect(await file.exists(), isTrue);
  });
}

class _FakeProcess implements Process {
  final exit = Completer<int>();
  bool killed = false;

  @override
  Future<int> get exitCode => exit.future;

  @override
  Stream<List<int>> get stdout => const Stream.empty();

  @override
  Stream<List<int>> get stderr => const Stream.empty();

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) => killed = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

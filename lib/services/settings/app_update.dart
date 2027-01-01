import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Service that loads release information and installers of the app.
class AppUpdateService {
  /// Instance of the app update service.
  static final AppUpdateService _instance = AppUpdateService._();

  /// Private constructor of the service.
  AppUpdateService._();

  static const _timeout = Duration(seconds: 30);

  /// Restart flags limiting the restart of the app to updates: no restart
  /// after a crash, a hang or a reboot.
  static const restartFlags = 1 | 2 | 8;

  /// Maximum duration of the installation of an update.
  static const installTimeout = Duration(minutes: 5);
  static const _folderPrefix = 'mml_update_';

  /// Returns the singleton instance of the [AppUpdateService].
  static AppUpdateService getInstance() {
    return _instance;
  }

  /// Returns the release information found at the [uri].
  Future<Map<String, dynamic>> getRelease(Uri uri) async {
    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('Status ${response.statusCode}', uri: uri);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Downloads the installer from the [uri] as [fileName] into a new
  /// `mml_update_` folder of the [downloadLocation]. Nothing is kept if the
  /// download fails.
  Future<File> download(Uri uri, String fileName) async {
    final client = http.Client();
    final folder = await downloadLocation(
      Platform.resolvedExecutable,
      Platform.environment,
    ).createTemp(_folderPrefix);
    try {
      final response = await client
          .send(http.Request('GET', uri))
          .timeout(_timeout);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Status ${response.statusCode}', uri: uri);
      }
      final file = File('${folder.path}${Platform.pathSeparator}$fileName');
      final sink = file.openWrite();
      try {
        await sink.addStream(response.stream.timeout(_timeout));
      } finally {
        await sink.close();
      }
      return file;
    } catch (_) {
      await folder.delete(recursive: true);
      rethrow;
    } finally {
      client.close();
    }
  }

  /// Deletes installers left over from previous updates.
  Future<void> deleteLeftovers() => deleteUpdateFolders(
    {
      downloadLocation(Platform.resolvedExecutable, Platform.environment).path,
      Directory.systemTemp.path,
    }.map(Directory.new),
  );

  /// Installs the downloaded installer [file] when the app runs as an
  /// installed msix package on Windows and registers the app to be restarted
  /// by Windows after the update. When the installation fails, exceeds the
  /// [installTimeout] or the app is not packaged, the installer is shown or opened with the default
  /// application of the operating system.
  Future<void> openInstaller(File file) async {
    if (Platform.isWindows) {
      final paths = executables(Platform.environment);
      if (packageName(Platform.resolvedExecutable) != null) {
        _restartAfterUpdate(true);
        if (await run(paths.powershell, installArguments(file.path))) {
          return;
        }
        _restartAfterUpdate(false);
        await Process.start(paths.explorer, ['/select,', file.path]);
        return;
      }
      await Process.start(paths.explorer, [file.path]);
    } else if (Platform.isMacOS) {
      await Process.start('open', [file.path]);
    } else {
      await Process.start('xdg-open', [file.parent.path]);
    }
  }

  static void _restartAfterUpdate(bool enabled) {
    try {
      final kernel32 = DynamicLibrary.open('kernel32.dll');
      if (!enabled) {
        kernel32.lookupFunction<Int32 Function(), int Function()>(
          'UnregisterApplicationRestart',
        )();
        return;
      }
      kernel32.lookupFunction<
        Int32 Function(Pointer<Uint16>, Uint32),
        int Function(Pointer<Uint16>, int)
      >('RegisterApplicationRestart')(nullptr, restartFlags);
    } catch (_) {
      // Without the restart registration the update still runs; the admin
      // starts the app again.
    }
  }

  /// Runs the [executable] with the [arguments] started by [start] and
  /// returns whether it exited successfully within the [timeout]. A process
  /// exceeding the [timeout] is killed.
  static Future<bool> run(
    String executable,
    List<String> arguments, {
    Duration timeout = installTimeout,
    Future<Process> Function(String, List<String>) start = Process.start,
  }) async {
    final Process process;
    try {
      process = await start(executable, arguments);
    } on ProcessException {
      return false;
    }
    process.stdout.drain<void>();
    process.stderr.drain<void>();
    try {
      return await process.exitCode.timeout(timeout) == 0;
    } on TimeoutException {
      process.kill();
      return false;
    }
  }

  /// Returns the full paths of PowerShell and the Windows Explorer within the
  /// `SystemRoot` of the [environment], defaulting to `C:\Windows`.
  static ({String powershell, String explorer}) executables(
    Map<String, String> environment,
  ) {
    final root = environment['SystemRoot'] ?? r'C:\Windows';
    return (
      powershell: '$root\\System32\\WindowsPowerShell\\v1.0\\powershell.exe',
      explorer: '$root\\explorer.exe',
    );
  }

  /// Returns the name of the msix package containing the [executable], or
  /// `null` when the [executable] is not part of an installed msix package.
  static String? packageName(String executable) {
    final segments = executable.split(RegExp(r'[\\/]'));
    final index = segments.indexWhere((s) => s.toLowerCase() == 'windowsapps');
    if (index < 0 || index + 2 >= segments.length) {
      return null;
    }
    final parts = segments[index + 1].split('_');
    if (parts.length != 5 || parts.first.isEmpty) {
      return null;
    }
    return parts.first;
  }

  /// Returns the folder installers are downloaded into. An msix-packaged
  /// [executable] uses the existing `Downloads` folder of the user profile
  /// found in the [environment], so that the installer is visible outside of
  /// the package. Otherwise the temporary directory is used.
  static Directory downloadLocation(
    String executable,
    Map<String, String> environment,
  ) {
    final profile = environment['USERPROFILE'];
    if (packageName(executable) != null && profile != null) {
      final downloads = Directory('$profile${Platform.pathSeparator}Downloads');
      if (downloads.existsSync()) {
        return downloads;
      }
    }
    return Directory.systemTemp;
  }

  /// Deletes all `mml_update_` folders within the [locations] and ignores
  /// folders that cannot be deleted.
  static Future<void> deleteUpdateFolders(Iterable<Directory> locations) async {
    for (final location in locations) {
      try {
        await for (final entry in location.list()) {
          final name = entry.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
          if (entry is Directory && name.startsWith(_folderPrefix)) {
            try {
              await entry.delete(recursive: true);
            } catch (_) {
              // A folder in use is deleted after the next start.
            }
          }
        }
      } catch (_) {
        // A location, which can not be read, has no update folders.
      }
    }
  }

  /// Returns the [value] as a single-quoted PowerShell string literal.
  static String quote(String value) =>
      "'${value.replaceAllMapped(RegExp('[\'‘-‛]'), (m) => '${m[0]}${m[0]}')}'";

  /// Returns the PowerShell arguments that install the msix at [msixPath] as
  /// an update and shut down the running app for it.
  static List<String> installArguments(String msixPath) => [
    '-NoProfile',
    '-NonInteractive',
    '-Command',
    'Add-AppxPackage -Path ${quote(msixPath)} -ForceApplicationShutdown',
  ];
}

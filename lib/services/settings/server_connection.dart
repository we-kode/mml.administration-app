import 'package:mml_admin/services/account/auth.dart';
import 'package:mml_admin/types/common/storage_key.dart';
import 'package:mml_admin/services/common/secure_storage.dart';
import 'package:signalr_pure/signalr_pure.dart' hide Stream;

/// Connection data of the server the admin is logged in to: its name and the
/// headers, which authenticate the app and the admin outside of the
/// [ApiService], e.g. for sockets and players.
abstract final class ServerConnection {
  /// Returns the name of the server.
  static Future<String?> server() =>
      SecureStorageService.getInstance().get(StorageKey.serverName);

  /// Returns the headers with the app key and a valid access token.
  static Future<Map<String, String>> headers() async {
    var appKey = await SecureStorageService.getInstance().get(
      StorageKey.appKey,
    );
    var token = await AuthService.getInstance().validAccessToken();
    return {'App-Key': '$appKey', 'Authorization': 'Bearer $token'};
  }

  /// Builds the not yet started connection to the hub at the [path] of the
  /// server, which reconnects by itself, if [reconnect] is set.
  static Future<HubConnection> hub(
    String path, {
    bool reconnect = false,
  }) async {
    var server = await ServerConnection.server();
    var headers = await ServerConnection.headers();
    return (HubConnectionBuilder()
          ..url = 'https://$server/$path'
          ..httpConnectionOptions = HttpConnectionOptions(headers: headers)
          ..logLevel = LogLevel.error
          ..reconnect = reconnect)
        .build();
  }
}

import 'package:mml_admin/services/settings/server_connection.dart';
import 'package:mml_admin/models/clients/client_registration.dart';
import 'package:signalr_pure/signalr_pure.dart';

/// Function called when the actual registration token has been updated.
typedef UpdateTokenFunction = void Function(ClientRegistration tokenInfo);

/// Function called, when a client registered successful.
typedef ClientRegisteredFunction = void Function(String clientId);

/// Service creating a socket connection to the server for getting registration tokens.
class RegistrationService {
  /// The SingalR connection.
  late HubConnection _connection;

  /// Function called, when a cleint has been updated.
  final UpdateTokenFunction onUpdate;

  /// Function called, when a client registered successful.
  final ClientRegisteredFunction onRegistered;

  /// Initialize the [RegistrationService]].
  RegistrationService({required this.onUpdate, required this.onRegistered});

  /// Connects to the server socket.
  Future<void> connect() async {
    final serverName = await ServerConnection.server();
    _connection = await ServerConnection.hub('hub/client', reconnect: true);
    _connection.on('REGISTER_TOKEN_UPDATED', (args) {
      if (args.isNotEmpty) {
        var info = args.first as Map<String, dynamic>;
        var tokenInfo = ClientRegistration.fromJson(info);
        tokenInfo.endpoint = info['serverName'] ?? serverName;
        onUpdate(tokenInfo);
      }
    });
    _connection.on(
      'CLIENT_REGISTERED',
      (clientIds) => onRegistered(clientIds.first),
    );

    await _connection.startAsync();
    await _connection.sendAsync('SubscribeToClientRegistration', []);
  }

  /// Stops the scoket connection.
  Future<void> close() async {
    await _connection.stopAsync();
  }
}

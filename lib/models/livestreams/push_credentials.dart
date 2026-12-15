/// Credentials, with which encoders send to a livestream. They are only shown
/// once after they are created.
class PushCredentials {
  /// User name of encoders, which need one.
  final String username;

  /// Password or stream key.
  final String password;

  /// Initializes the credentials.
  const PushCredentials({required this.username, required this.password});

  /// Converts a json object/map to the model.
  factory PushCredentials.fromJson(Map<String, dynamic> json) =>
      PushCredentials(
        username: json['username'] as String,
        password: json['password'] as String,
      );
}

import 'package:json_annotation/json_annotation.dart';

part 'livestream_secret.g.dart';

/// New credentials of the source of a livestream. They are only sent to the
/// server and never loaded.
@JsonSerializable(includeIfNull: false, createFactory: false)
class LivestreamSecret {
  /// User name of the source.
  String? username;

  /// Password of the source or passphrase of a SRT source.
  String? password;

  /// Token or api key of the source.
  String? token;

  /// Query parameters of the source url, which contain credentials.
  String? query;

  /// Initializes the credentials.
  LivestreamSecret({this.username, this.password, this.token, this.query});

  /// Whether no credential is entered.
  @JsonKey(includeToJson: false)
  bool get isEmpty => [
    username,
    password,
    token,
    query,
  ].every((value) => value == null || value.isEmpty);

  /// Converts the model to a json object/map.
  Map<String, dynamic> toJson() => _$LivestreamSecretToJson(this);
}

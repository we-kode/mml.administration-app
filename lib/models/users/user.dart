import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/roles/role.dart';

part 'user.g.dart';

/// User model that holds all information of an admin user.
@JsonSerializable(includeIfNull: false)
class User extends ModelBase {
  /// Id of the user.
  final int? id;

  /// Name of the user.
  String? name;

  /// Bool that indicates, whether the user is confirmed or not.
  ///
  /// If not the user must change the password on next login.
  final bool? isConfirmed;

  /// Password of the user.
  ///
  /// Only to be set if a new user gets created.
  String? password;

  /// Current password of the user.
  ///
  /// Only to be set if the users password should be changed.
  String? oldPassword;

  /// New password of the user.
  ///
  /// Only to be set if the users password should be changed.
  String? newPassword;

  /// Roles assigned to the user. Sent as ids; null keeps the roles on the
  /// server.
  @JsonKey(toJson: _roleIds)
  List<Role>? roles;

  /// Whether the signed in admin may reset the password. Null on servers,
  /// which cannot reset it and take a new password with the user instead.
  @JsonKey(includeToJson: false)
  final bool? canResetPassword;

  /// Creates a new user instance with the given values.
  User({
    this.id,
    this.name,
    this.isConfirmed,
    this.password,
    this.oldPassword,
    this.newPassword,
    this.roles,
    this.canResetPassword,
    super.isDeletable,
  });

  /// Converts a json object/map to the user model.
  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  /// Converts the current user model to a json object/map.
  Map<String, dynamic> toJson() => _$UserToJson(this);

  @override
  String getDisplayDescription() {
    return name!;
  }

  @override
  dynamic getIdentifier() {
    return id;
  }

  @override
  List<ModelBase>? getTags() {
    return roles;
  }

  static List<int?>? _roleIds(List<Role>? roles) =>
      roles?.map((role) => role.id).toList();
}

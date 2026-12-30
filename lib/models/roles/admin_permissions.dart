import 'package:json_annotation/json_annotation.dart';
import 'package:mml_admin/types/roles/permissions.dart';

part 'admin_permissions.g.dart';

/// The effective permissions of the signed in admin, combined from all roles.
@JsonSerializable()
class AdminPermissions {
  /// Granted permissions. Contains [Permissions.fullAccess] if a role grants
  /// every permission.
  final List<String> permissions;

  /// Whether the admin has the superadmin role.
  final bool isSuperadmin;

  /// Creates a new instance with the given values.
  const AdminPermissions({
    this.permissions = const [],
    this.isSuperadmin = false,
  });

  /// Permissions of servers without roles, which allow every admin everything.
  static const AdminPermissions all = AdminPermissions(
    permissions: [Permissions.fullAccess],
  );

  /// Converts a json object/map to the permissions model.
  factory AdminPermissions.fromJson(Map<String, dynamic> json) =>
      _$AdminPermissionsFromJson(json);

  /// Converts the permissions to a json object/map.
  Map<String, dynamic> toJson() => _$AdminPermissionsToJson(this);

  /// Whether at least one of the permissions in [anyOf] is granted.
  bool can(List<String> anyOf) =>
      permissions.contains(Permissions.fullAccess) ||
      anyOf.any(permissions.contains);
}

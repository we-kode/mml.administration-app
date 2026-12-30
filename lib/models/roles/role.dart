import 'package:json_annotation/json_annotation.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/types/roles/permissions.dart';

part 'role.g.dart';

/// Admin role with the permissions it grants.
@JsonSerializable(includeIfNull: false)
class Role extends ModelBase {
  /// Id of the role.
  final int? id;

  /// Name of the role.
  String? name;

  /// Granted permissions. Contains only [Permissions.fullAccess] if the role
  /// grants every permission.
  List<String> permissions;

  /// Whether the role is the superadmin role, which can neither be changed nor
  /// deleted.
  final bool isProtected;

  /// Creates a new role instance with the given values.
  Role({
    this.id,
    this.name,
    List<String>? permissions,
    this.isProtected = false,
    bool? isDeletable,
  }) : permissions = permissions ?? [],
       super(isDeletable: isDeletable ?? !isProtected);

  /// Converts a json object/map to the role model.
  factory Role.fromJson(Map<String, dynamic> json) => _$RoleFromJson(json);

  /// Converts the current role model to a json object/map.
  Map<String, dynamic> toJson() => _$RoleToJson(this);

  /// Whether the role grants every permission.
  bool get isFullAccess => permissions.contains(Permissions.fullAccess);

  @override
  String getDisplayDescription() {
    return name ?? '';
  }

  @override
  String? getSubtitle(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return isFullAccess
        ? locales.fullAccess
        : locales.permissionCount(permissions.length);
  }

  @override
  Icon? getPrefixIcon(BuildContext context) {
    return Icon(icon);
  }

  /// Icon of roles, which distinguishes them from groups.
  IconData get icon =>
      isProtected ? Symbols.admin_panel_settings : Symbols.shield_person;

  @override
  IconData? get tagIcon => icon;

  @override
  dynamic getIdentifier() {
    return id;
  }

  @override
  bool operator ==(Object other) {
    return other is Role && other.id != null && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

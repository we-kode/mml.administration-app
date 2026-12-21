import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/extensions/permission_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/role.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/permission.dart';
import 'package:mml_admin/services/role.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/types/permissions.dart';

/// View model for the role edit and create dialog.
class RoleEditDialogViewModel extends ChangeNotifier {
  final MessengerService _messengerService = MessengerService.getInstance();
  final PermissionService _permissions = PermissionService.getInstance();
  final RouterService _routerService = RouterService.getInstance();

  final RoleService _roleService;

  /// Creates the view model. The [service] is only passed in tests.
  RoleEditDialogViewModel({RoleService? service})
    : _roleService = service ?? RoleService.getInstance();

  /// Key of the role edit form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late BuildContext _context;

  /// The role to be created or edited.
  late Role role;

  /// All permissions that can be granted, grouped by their area sorted by the
  /// translated area name.
  Map<String, List<String>> catalog = {};

  /// The permissions each permission requires, e.g. viewing for editing.
  Map<String, List<String>> requirements = {};

  /// Locales of the application.
  late AppLocalizations locales;

  bool _hadFullAccess = false;

  /// Whether the role was loaded successfully.
  bool roleLoadedSuccessfully = false;

  /// Name of the role name field in the errors response.
  final String nameField = 'Name';

  /// Longest name of a role accepted by the server.
  final int maxNameLength = 256;

  /// Map of errors from the server.
  Map<String, List<String>> errors = {};

  /// Whether full access may be granted, which only superadmins may.
  bool get canGrantFullAccess => _permissions.isSuperadmin;

  /// Whether the role can be changed: the superadmin role is read-only, roles
  /// with full access are only changed by superadmins and other admins need
  /// the permission to create or edit roles.
  bool get isEditable =>
      !role.isProtected &&
      (canGrantFullAccess || !_hadFullAccess) &&
      _permissions.can([
        role.id == null ? Permissions.rolesCreate : Permissions.rolesEdit,
      ]);

  /// Initializes the view model and loads the role with the given [roleId] or
  /// creates a new role if the id is not passed.
  Future<bool> init(BuildContext context, int? roleId) async {
    locales = AppLocalizations.of(context)!;
    _context = context;

    try {
      requirements = await _roleService.getCatalog();
      catalog = {};
      for (var permission in requirements.keys) {
        catalog
            .putIfAbsent(PermissionLabels.area(permission), () => [])
            .add(permission);
      }

      for (var permissions in catalog.values) {
        var order = {for (var p in permissions) p: permissions.indexOf(p)};
        int depth(String p) => (requirements[p] ?? const <String>[]).length;
        permissions.sort((a, b) {
          var byDepth = depth(a).compareTo(depth(b));
          return byDepth != 0 ? byDepth : order[a]!.compareTo(order[b]!);
        });
      }

      catalog = {
        for (var area
            in catalog.keys.toList()..sort(
              (a, b) => locales
                  .permissionArea(a)
                  .toLowerCase()
                  .compareTo(locales.permissionArea(b).toLowerCase()),
            ))
          area: catalog[area]!,
      };

      role = roleId == null ? Role() : await _roleService.getRole(roleId);
      _hadFullAccess = role.isFullAccess;
      roleLoadedSuccessfully = true;
      notifyListeners();
      return true;
    } catch (e) {
      if (e is DioException && e.response?.statusCode == HttpStatus.notFound) {
        _messengerService.showMessage(_messengerService.notFound);
      }

      if (context.mounted) Navigator.pop(context, true);
      return false;
    }
  }

  /// Grants every permission, if [fullAccess] is true, or none otherwise.
  void setFullAccess(bool fullAccess) {
    role.permissions = fullAccess ? [Permissions.fullAccess] : [];
    notifyListeners();
  }

  /// Grants the [permission] with all permissions it requires or removes it
  /// with all permissions requiring it.
  void setPermission(String permission, bool granted) {
    _set(permission, granted);
    notifyListeners();
  }

  void _set(String permission, bool granted) {
    if (granted) {
      role.permissions = {
        ...role.permissions,
        ...?requirements[permission],
        permission,
      }.toList();
    } else {
      role.permissions = [
        for (var other in role.permissions)
          if (other != permission &&
              !(requirements[other] ?? const []).contains(permission))
            other,
      ];
    }
  }

  /// Returns the permissions of other areas the [permission] requires.
  List<String> foreignRequirements(String permission) => [
    for (var required in requirements[permission] ?? const <String>[])
      if (PermissionLabels.area(required) != PermissionLabels.area(permission))
        required,
  ];

  /// Returns whether all (true), none (false) or some (null) permissions of
  /// the [area] are granted.
  bool? areaState(String area) {
    var granted = catalog[area]!.where(role.permissions.contains).length;
    return granted == 0
        ? false
        : (granted == catalog[area]!.length ? true : null);
  }

  /// Grants or removes all permissions of the [area].
  void setArea(String area, bool granted) {
    for (var permission in catalog[area]!) {
      _set(permission, granted);
    }

    notifyListeners();
  }

  /// Validates the given role [name] and returns an error message or null if
  /// the [name] is valid.
  String? validateName(String? name) {
    var error = (name ?? '').trim().isNotEmpty ? null : locales.invalidRoleName;
    if (errors.containsKey(nameField) && errors[nameField]!.isNotEmpty) {
      error =
          '${error != null ? '$error\n' : ''}${errors[nameField]!.join('\n')}';
    }

    return error;
  }

  /// Clears the errors from the backend for the name field.
  void clearBackendErrors() {
    errors.remove(nameField);
  }

  /// Saves (creates or updates) the role and closes the dialog on success.
  void saveRole() async {
    var nav = Navigator.of(_context);
    showProgressIndicator();

    if (!roleLoadedSuccessfully || !formKey.currentState!.validate()) {
      _routerService.navigatorKey.currentState!.pop();
      return;
    }

    formKey.currentState!.save();
    var shouldClose = false;
    try {
      await _roleService.saveRole(role);
      shouldClose = true;
    } on DioException catch (e) {
      var statusCode = e.response?.statusCode;
      if (statusCode == HttpStatus.notFound) {
        _messengerService.showMessage(_messengerService.notFound);
        shouldClose = true;
      } else if (statusCode == HttpStatus.badRequest &&
          e.response!.data is Map) {
        errors = ((e.response!.data as Map)['errors'] as Map).map(
          (key, value) => MapEntry(key.toString(), List<String>.from(value)),
        );
        formKey.currentState!.validate();
      } else {
        var message = locales.adminChangeError(e.response?.data);
        if (message != null) {
          _messengerService.showMessage(message);
        }
      }
    } finally {
      _routerService.navigatorKey.currentState!.pop();
      if (shouldClose) {
        nav.pop(true);
      }
    }
  }
}

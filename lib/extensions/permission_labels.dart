import 'package:mml_admin/l10n/admin_app_localizations.dart';

/// Translated names of admin permissions and their areas. Unknown permissions
/// of newer servers are shown with their key.
extension PermissionLabels on AppLocalizations {
  /// Returns the area of the [permission], the part before its last dot.
  static String area(String permission) =>
      permission.substring(0, permission.lastIndexOf('.'));

  /// Returns the translated name of the permission [area].
  String permissionArea(String area) => switch (area) {
    'records' => records,
    'transcripts' => permissionAreaTranscripts,
    'share' => share,
    'groups' => groups,
    'clients' => devices,
    'livestreams' => livestreams,
    'announcements' => announcements,
    'shareRules' => permissionAreaShareRules,
    'statistics' => statistics,
    'federation.peers' => permissionAreaFederationPeers,
    'federation.invitations' => permissionAreaFederationInvitations,
    'federation.rules' => permissionAreaFederationRules,
    'federation.audit' => permissionAreaFederationAudit,
    'ai.jobs' => permissionAreaAiJobs,
    'ai.templates' => permissionAreaAiTemplates,
    'ai.genres' => permissionAreaAiGenres,
    'settings' => permissionAreaSettings,
    'admins' => adminUsers,
    'roles' => roles,
    _ => area,
  };

  /// Returns the translated name of the [permission] including its area.
  String permissionName(String permission) =>
      '${permissionArea(area(permission))} – ${permissionAction(permission)}';

  /// Returns the translated name of the [permission] within its area.
  String permissionAction(String permission) => switch (permission.substring(
    permission.lastIndexOf('.') + 1,
  )) {
    'view' => permissionView,
    'create' => permissionCreate,
    'edit' => permissionEdit,
    'delete' => permissionDelete,
    'upload' => permissionUpload,
    'assignGroups' => permissionAssignGroups,
    'lock' => permissionLock,
    'sync' => permissionSync,
    'export' => permissionExport,
    'register' => permissionRegister,
    'statistics' =>
      permission == 'settings.statistics' ? statistics : permissionStatistics,
    'control' => permissionControl,
    'credentials' => permissionCredentials,
    'approve' => permissionApprove,
    'unlink' => permissionUnlink,
    'address' => permissionAddress,
    'start' => permissionStart,
    'cancel' => permissionCancel,
    'reprocess' => permissionReprocess,
    'assignRoles' => permissionAssignRoles,
    'compression' => permissionSettingsCompression,
    'uploadValidation' => uploadValidation,
    'share' => shareSettings,
    'ai' => permissionSettingsAi,
    'federation' => auditRetention,
    'storage' => permissionSettingsStorage,
    _ => permission,
  };

  /// Returns the message of an error code returned by the server for changes
  /// of admins and roles, e.g. `LAST_SUPERADMIN`, or null for unknown codes.
  String? adminChangeError(Object? code) => switch (code) {
    'SELF_DELETE' => errorSelfDelete,
    'OWN_ROLES' => errorOwnRoles,
    'LAST_SUPERADMIN' => errorLastSuperadmin,
    'SUPERADMIN_REQUIRED' => errorSuperadminRequired,
    'ROLE_PROTECTED' => errorRoleProtected,
    _ => null,
  };
}

import 'package:flutter/foundation.dart';
import 'package:mml_admin/services/federation/federation.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the settings of the synchronization with partners.
class SettingsSyncViewModel extends ChangeNotifier with DisposableNotifier {
  final FederationService _service = FederationService.getInstance();

  /// Days the audit log is kept, 0 keeps it until it is deleted manually.
  int auditRetentionDays = AuditRetention.defaultDays;

  /// Whether the settings can be changed.
  bool get canChange =>
      PermissionService.getInstance().can([Permissions.settingsFederation]);

  /// Loads the settings.
  Future<void> load() async {
    auditRetentionDays = await _service.getAuditRetention();
  }

  /// Sets the [days] the audit log is kept.
  Future<void> setAuditRetention(int days) async {
    try {
      await _service.setAuditRetention(days);
      auditRetentionDays = days;
    } catch (_) {
      // Errors are shown by the api service.
    }
    notifyListeners();
  }
}

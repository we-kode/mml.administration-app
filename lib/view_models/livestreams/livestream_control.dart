import 'package:flutter/foundation.dart';
import 'package:mml_admin/services/livestreams/livestreams.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';

/// View model of the button, which starts and stops a livestream.
class LivestreamControlViewModel extends ChangeNotifier {
  bool _disposed = false;

  /// Whether the livestream is being started or stopped.
  bool changing = false;

  /// Whether the admin may start and stop livestreams.
  bool get canControl =>
      PermissionService.getInstance().can([Permissions.livestreamsControl]);

  /// Starts the livestream with the [id], if it is [stopped], or stops it.
  Future<void> toggle(String id, {required bool stopped}) async {
    changing = true;
    notifyListeners();
    try {
      await LivestreamService.getInstance().startOrStop(id, stopped: stopped);
    } catch (_) {
      // The api service shows the error.
    }

    changing = false;
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

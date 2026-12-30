import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/dialogs/delete_dialog.dart';
import 'package:mml_admin/manager/image_cache_manager.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the image cache of the app.
class SettingsCacheViewModel extends ChangeNotifier with DisposableNotifier {
  /// Days the images are kept.
  int get duration => ImageCacheManager().durationLimit;

  /// Size of the images in MB.
  ValueNotifier<double> get size => ImageCacheManager().cacheSizeMB;

  /// Sets the [days] the images are kept.
  Future<void> setDuration(int days) async {
    await ImageCacheManager().updateLimits(maxCacheTime: days);
    notifyListeners();
  }

  /// Removes all images after the user confirmed it.
  Future<void> clear(BuildContext context) async {
    if (!await showDeleteDialog(context)) {
      return;
    }

    var messenger = MessengerService.getInstance();
    try {
      await ImageCacheManager().clearCache();
      messenger.showMessage(messenger.cacheCleared);
    } catch (_) {
      messenger.showMessage(messenger.cacheClearedFailed);
    }
  }
}

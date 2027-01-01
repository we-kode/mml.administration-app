import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/services/livestreams/livestream_hub.dart';

/// View model, which updates the fields of a livestream with the changes sent
/// by the server.
class LivestreamLiveViewModel extends ChangeNotifier {
  /// The livestream, whose fields are updated.
  Livestream livestream;

  late final List<StreamSubscription> _subscriptions;

  /// Initializes the view model and follows the [livestream].
  LivestreamLiveViewModel(this.livestream) {
    var hub = LivestreamHubService.getInstance();
    _subscriptions = [
      hub.statusChanges.listen((change) {
        if (change.$1 == livestream.recordId) {
          livestream.state = change.$2;
          notifyListeners();
        }
      }),
      hub.listenerChanges.listen((change) {
        if (change.$1 == livestream.recordId) {
          livestream
            ..listeners = change.$2
            ..fallbackListeners = change.$3;
          notifyListeners();
        }
      }),
    ];
  }

  @override
  void dispose() {
    for (var subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/services/livestreams/livestream_hub.dart';

/// Rebuilds [builder], when the state or the listeners of the [livestream]
/// change on the server, and updates the fields of the [livestream].
class LivestreamLiveBuilder extends StatefulWidget {
  /// The livestream, whose fields are updated with the changes.
  final Livestream livestream;

  /// Builds the widget with the current fields of the [livestream].
  final WidgetBuilder builder;

  /// Initializes the builder.
  const LivestreamLiveBuilder({
    super.key,
    required this.livestream,
    required this.builder,
  });

  @override
  State<LivestreamLiveBuilder> createState() => _LivestreamLiveBuilderState();
}

class _LivestreamLiveBuilderState extends State<LivestreamLiveBuilder> {
  final List<StreamSubscription> _subscriptions = [];

  @override
  void initState() {
    super.initState();
    final hub = LivestreamHubService.getInstance();
    _subscriptions.addAll([
      hub.statusChanges.listen((change) {
        if (change.$1 == widget.livestream.recordId) {
          setState(() => widget.livestream.state = change.$2);
        }
      }),
      hub.listenerChanges.listen((change) {
        if (change.$1 == widget.livestream.recordId) {
          setState(() {
            widget.livestream.listeners = change.$2;
            widget.livestream.fallbackListeners = change.$3;
          });
        }
      }),
    ]);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

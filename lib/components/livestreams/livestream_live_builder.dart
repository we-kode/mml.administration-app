import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/livestreams/livestream.dart';
import 'package:mml_admin/view_models/livestreams/livestream_live.dart';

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
  late final LivestreamLiveViewModel _vm = LivestreamLiveViewModel(
    widget.livestream,
  );

  @override
  void initState() {
    super.initState();
    _vm.addListener(_update);
  }

  @override
  void didUpdateWidget(LivestreamLiveBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    _vm.livestream = widget.livestream;
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  void _update() => setState(() {});

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

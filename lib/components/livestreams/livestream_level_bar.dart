import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/models/livestreams/livestream_level.dart';
import 'package:mml_admin/services/livestreams/livestream_hub.dart';

/// Bar, which shows the loudness of a livestream live, while it is visible.
class LivestreamLevelBar extends StatefulWidget {
  /// Id of the livestream.
  final String id;

  /// Width of the bar.
  final double width;

  /// Initializes the bar.
  const LivestreamLevelBar({super.key, required this.id, this.width = 64});

  @override
  State<LivestreamLevelBar> createState() => _LivestreamLevelBarState();
}

class _LivestreamLevelBarState extends State<LivestreamLevelBar> {
  final LivestreamHubService _hub = LivestreamHubService.getInstance();

  @override
  void initState() {
    super.initState();
    _hub.subscribeLevels(widget.id);
  }

  @override
  void didUpdateWidget(LivestreamLevelBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) {
      _hub.unsubscribeLevels(oldWidget.id);
      _hub.subscribeLevels(widget.id);
    }
  }

  @override
  void dispose() {
    _hub.unsubscribeLevels(widget.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ValueListenableBuilder<LivestreamLevel?>(
      valueListenable: _hub.levels(widget.id),
      builder: (context, level, _) => SizedBox(
        width: widget.width,
        child: LinearProgressIndicator(
          value: level?.level ?? 0,
          minHeight: WkdSpace.s1 * 1.5,
          borderRadius: BorderRadius.circular(WkdShape.extraSmall),
          color: colors.primary,
          backgroundColor: colors.outlineVariant,
        ),
      ),
    );
  }
}

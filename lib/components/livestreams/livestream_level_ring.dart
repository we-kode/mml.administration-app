import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/livestreams/livestream_level.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/services/livestreams/livestream_hub.dart';
import 'package:mml_admin/theme/wkd_size.dart';

/// Icon of the kind of a livestream in a thin circle, which is colored while
/// it is live and pulses with its loudness.
class LivestreamLevelRing extends StatefulWidget {
  /// Id of the livestream.
  final String id;

  /// Whether the livestream is live, so the ring shows its loudness.
  final bool live;

  /// Whether the livestream sends video.
  final bool video;

  /// Initializes the ring.
  const LivestreamLevelRing({
    super.key,
    required this.id,
    required this.live,
    this.video = false,
  });

  @override
  State<LivestreamLevelRing> createState() => _LivestreamLevelRingState();
}

class _LivestreamLevelRingState extends State<LivestreamLevelRing> {
  static const double _size = WkdSpace.s8;
  static const double _hairline = WkdSpace.s1 / 4;
  static const double _liveBorder = WkdSpace.s1 / 2;
  static const double _pulseOpacity = 0.35;

  final LivestreamHubService _hub = LivestreamHubService.getInstance();

  @override
  void initState() {
    super.initState();
    if (widget.live) {
      _hub.subscribeLevels(widget.id);
    }
  }

  @override
  void didUpdateWidget(LivestreamLevelRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id == widget.id && oldWidget.live == widget.live) {
      return;
    }
    if (oldWidget.live) {
      _hub.unsubscribeLevels(oldWidget.id);
    }
    if (widget.live) {
      _hub.subscribeLevels(widget.id);
    }
  }

  @override
  void dispose() {
    if (widget.live) {
      _hub.unsubscribeLevels(widget.id);
    }
    super.dispose();
  }

  Widget _ring(double level) {
    final colors = Theme.of(context).colorScheme;
    final color = widget.live ? colors.primary : colors.onSurfaceVariant;
    return Center(
      child: Container(
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: widget.live ? colors.primary : colors.outlineVariant,
            width: widget.live ? _liveBorder : _hairline,
          ),
          boxShadow: [
            if (level > 0) ...[
              BoxShadow(
                color: colors.primary.withValues(alpha: _pulseOpacity),
                spreadRadius: level * WkdSpace.s1 * 1.5,
              ),
              BoxShadow(
                color: colors.primary.withValues(alpha: _pulseOpacity / 2),
                spreadRadius: level * WkdSpace.s2 * 1.25,
              ),
            ],
          ],
        ),
        child: Icon(
          widget.video ? Symbols.videocam : Symbols.headphones,
          size: WkdSize.iconSmall,
          fill: widget.live ? 1 : 0,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.live) {
      return _ring(0);
    }
    return ValueListenableBuilder<LivestreamLevel?>(
      valueListenable: _hub.levels(widget.id),
      builder: (context, level, _) => _ring(level?.level ?? 0),
    );
  }
}

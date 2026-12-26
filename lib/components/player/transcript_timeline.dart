import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/player/record_player_bar.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/ai/transcript_segment.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/services/record_player.dart';

/// Parts of the transcript of a record with the times they are spoken. While
/// the record plays, the spoken part is marked and kept in view. A click on
/// a part plays the record from there.
class TranscriptTimeline extends StatefulWidget {
  /// The record of the transcript.
  final String recordId;

  /// The parts of the transcript.
  final List<TranscriptSegment> segments;

  /// The player, the instance of the [RecordPlayerService] by default.
  final RecordPlayerService? player;

  /// Initializes the timeline.
  const TranscriptTimeline({
    super.key,
    required this.recordId,
    required this.segments,
    this.player,
  });

  @override
  State<TranscriptTimeline> createState() => _TranscriptTimelineState();
}

class _TranscriptTimelineState extends State<TranscriptTimeline> {
  final GlobalKey _activeKey = GlobalKey();
  int? _shown;

  RecordPlayerService get _player =>
      widget.player ?? RecordPlayerService.getInstance();

  /// Returns the index of the part spoken at the current position or null,
  /// if the record is not played.
  int? _active() {
    if (_player.current.value != widget.recordId) {
      return null;
    }

    var seconds = _player.position.value.inMilliseconds / 1000;
    for (var i = widget.segments.length - 1; i >= 0; i--) {
      if (widget.segments[i].start <= seconds) {
        return i;
      }
    }
    return null;
  }

  /// Keeps the part at [active] in view, when another part is spoken.
  void _follow(int? active) {
    if (active == null || active == _shown) {
      return;
    }

    _shown = active;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var context = _activeKey.currentContext;
      if (context != null && context.mounted) {
        Scrollable.ensureVisible(
          context,
          alignment: _followAlignment,
          duration: const Duration(milliseconds: 200),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var theme = Theme.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_player.current, _player.position]),
      builder: (context, _) {
        var active = _active();
        _follow(active);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var (i, segment) in widget.segments.indexed)
              Tooltip(
                message: locales.transcriptSeek,
                waitDuration: const Duration(seconds: 1),
                child: InkWell(
                  key: i == active ? _activeKey : null,
                  borderRadius: BorderRadius.circular(WkdShape.extraSmall),
                  onTap: () => _player.playFrom(
                    widget.recordId,
                    Duration(milliseconds: (segment.start * 1000).round()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: WkdSpace.s2,
                      vertical: WkdSpace.s1,
                    ),
                    decoration: i == active
                        ? BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(
                              WkdShape.extraSmall,
                            ),
                          )
                        : null,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: WkdSpace.s3,
                      children: [
                        Text(
                          RecordPlayerBar.format(
                            Duration(
                              milliseconds: (segment.start * 1000).round(),
                            ),
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: i == active
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            segment.text,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: i == active
                                  ? theme.colorScheme.onPrimaryContainer
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Position of the spoken part in the view, from the top (0) to the bottom
/// (1).
const double _followAlignment = 0.3;

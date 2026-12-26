import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/player/record_play_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/services/record_player.dart';

/// Overlay of the cover of the record with the [recordId] in a list: a play
/// button on hover and, while the record is loaded, the pause button with a
/// slim seek bar at the bottom of the cover.
class RecordCoverPlayer extends StatefulWidget {
  /// The record of the cover.
  final String recordId;

  /// Initializes the overlay.
  const RecordCoverPlayer({super.key, required this.recordId});

  @override
  State<RecordCoverPlayer> createState() => _RecordCoverPlayerState();
}

class _RecordCoverPlayerState extends State<RecordCoverPlayer> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    var player = RecordPlayerService.getInstance();
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ValueListenableBuilder<String?>(
        valueListenable: player.current,
        builder: (context, current, _) {
          var loaded = current == widget.recordId;
          if (!loaded && !_hovered) {
            return const SizedBox.expand();
          }

          return Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: RecordPlayButton(
                  recordId: widget.recordId,
                  compact: true,
                ),
              ),
              if (loaded)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _seekBar(context, player),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _seekBar(BuildContext context, RecordPlayerService player) {
    var locales = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        void seek(double dx) {
          var total = player.duration.value;
          if (total == Duration.zero || constraints.maxWidth == 0) {
            return;
          }

          var fraction = (dx / constraints.maxWidth).clamp(0.0, 1.0);
          player.seek(total * fraction);
        }

        return Semantics(
          label: locales.playbackPosition,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => seek(details.localPosition.dx),
            onHorizontalDragUpdate: (details) => seek(details.localPosition.dx),
            child: Padding(
              padding: const EdgeInsets.only(top: WkdSpace.s1),
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  player.position,
                  player.duration,
                ]),
                builder: (context, _) {
                  var total = player.duration.value.inMilliseconds;
                  return LinearProgressIndicator(
                    minHeight: WkdSpace.s1,
                    value: total == 0
                        ? 0
                        : (player.position.value.inMilliseconds / total).clamp(
                            0.0,
                            1.0,
                          ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

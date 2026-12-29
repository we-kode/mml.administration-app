import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/player/record_play_button.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/player/record_playback.dart';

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
    var vm = RecordPlaybackViewModel(widget.recordId);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ListenableBuilder(
        listenable: vm.loadChanges,
        builder: (context, _) {
          var loaded = vm.isLoaded;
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
                  child: _seekBar(context, vm),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _seekBar(BuildContext context, RecordPlaybackViewModel vm) {
    var locales = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        void seek(double dx) {
          if (constraints.maxWidth > 0) {
            vm.seekTo(dx / constraints.maxWidth);
          }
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
                listenable: vm.positionChanges,
                builder: (context, _) => LinearProgressIndicator(
                  minHeight: WkdSpace.s1,
                  value: vm.progress,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

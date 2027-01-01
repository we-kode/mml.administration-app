import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/player/record_playback.dart';

/// Slim bar with the seek bar and the times of the record with the
/// [recordId], shown while the record is loaded in the player. A paused
/// record is stopped, once the bar is closed.
class RecordPlayerBar extends StatefulWidget {
  /// The record of the bar.
  final String recordId;

  /// Initializes the bar.
  const RecordPlayerBar({super.key, required this.recordId});

  /// Formats the [duration] as minutes and seconds, with hours if needed.
  static String format(Duration duration) {
    var seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    var minutes = duration.inMinutes % 60;
    return duration.inHours > 0
        ? '${duration.inHours}:${minutes.toString().padLeft(2, '0')}:$seconds'
        : '$minutes:$seconds';
  }

  @override
  State<RecordPlayerBar> createState() => _RecordPlayerBarState();
}

class _RecordPlayerBarState extends State<RecordPlayerBar> {
  RecordPlaybackViewModel get _vm => RecordPlaybackViewModel(widget.recordId);

  @override
  void initState() {
    super.initState();
    _vm.open();
  }

  @override
  void dispose() {
    _vm.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var format = RecordPlayerBar.format;
    var locales = AppLocalizations.of(context)!;
    var vm = _vm;
    return ListenableBuilder(
      listenable: vm.positionChanges,
      builder: (context, _) {
        if (!vm.isLoaded) {
          return const SizedBox.shrink();
        }

        var total = vm.duration;
        var position = vm.position > total ? total : vm.position;
        var style = Theme.of(context).textTheme.labelMedium!.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s4),
          child: Row(
            children: [
              Text(format(position), style: style),
              Expanded(
                child: Semantics(
                  label: locales.playbackPosition,
                  child: Slider(
                    value: position.inMilliseconds.toDouble(),
                    max: total.inMilliseconds.toDouble(),
                    semanticFormatterCallback: (_) => format(position),
                    onChanged: total == Duration.zero
                        ? null
                        : (value) =>
                              vm.seek(Duration(milliseconds: value.round())),
                  ),
                ),
              ),
              Text(format(total), style: style),
            ],
          ),
        );
      },
    );
  }
}

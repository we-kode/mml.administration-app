import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/player/record_player_bar.dart';
import 'package:mml_admin/view_models/player/record_playback.dart';

/// Duration of a record, which shows the played time before it, while the
/// record is played.
class RecordPlayTime extends StatelessWidget {
  /// Id of the record.
  final String recordId;

  /// The formatted duration of the record.
  final String duration;

  /// Initializes the time.
  const RecordPlayTime({
    super.key,
    required this.recordId,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    var vm = RecordPlaybackViewModel(recordId);
    var style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return ListenableBuilder(
      listenable: vm.positionChanges,
      builder: (context, _) => Text(
        vm.isLoaded
            ? '${RecordPlayerBar.format(vm.position)} / $duration'
            : duration,
        style: style,
      ),
    );
  }
}

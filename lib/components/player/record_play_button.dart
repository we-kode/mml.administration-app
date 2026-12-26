import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/services/record_player.dart';

/// Button, which plays or pauses the record with the [recordId].
class RecordPlayButton extends StatelessWidget {
  /// The record to play.
  final String recordId;

  /// Whether the button is small with a tonal container to sit on top of a
  /// cover.
  final bool compact;

  /// Initializes the button.
  const RecordPlayButton({
    super.key,
    required this.recordId,
    this.compact = false,
  });

  static const double _compactSize = WkdSpace.s8 - WkdSpace.s1;
  static const double _compactIconSize = WkdSpace.s4 + WkdSpace.s1;

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    var player = RecordPlayerService.getInstance();
    return ListenableBuilder(
      listenable: Listenable.merge([player.current, player.playing]),
      builder: (context, _) {
        var playing = player.current.value == recordId && player.playing.value;
        var icon = Icon(playing ? Symbols.pause : Symbols.play_arrow, fill: 1);
        var tooltip = playing ? locales.pause : locales.play;
        void onPressed() => player.toggle(recordId);
        return compact
            ? IconButton.filledTonal(
                onPressed: onPressed,
                icon: icon,
                iconSize: _compactIconSize,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: _compactSize,
                  height: _compactSize,
                ),
                tooltip: tooltip,
              )
            : IconButton(onPressed: onPressed, icon: icon, tooltip: tooltip);
      },
    );
  }
}

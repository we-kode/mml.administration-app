import 'package:desktop_drop/desktop_drop.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Area on which files and folders can be dropped to upload them. While
/// files are dragged over the [child], a hint covers it.
class UploadDropTarget extends StatefulWidget {
  /// Content of the area.
  final Widget child;

  /// Called with the paths of the dropped files and folders.
  final void Function(List<String> paths) onDrop;

  /// Whether files can be dropped.
  final bool enabled;

  /// Hint shown while files are dragged, the one for audio files by default.
  final String? hint;

  /// Initializes the area.
  const UploadDropTarget({
    super.key,
    required this.child,
    required this.onDrop,
    this.enabled = true,
    this.hint,
  });

  @override
  State<UploadDropTarget> createState() => _UploadDropTargetState();
}

class _UploadDropTargetState extends State<UploadDropTarget> {
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    return DropTarget(
      enable: widget.enabled,
      onDragEntered: (_) => setState(() => _dragging = true),
      onDragExited: (_) => setState(() => _dragging = false),
      onDragDone: (details) {
        setState(() => _dragging = false);
        var paths = [for (var file in details.files) file.path];
        if (paths.isNotEmpty) {
          widget.onDrop(paths);
        }
      },
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          if (_dragging)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.all(WkdSpace.s2),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(
                      alpha: _hintOpacity,
                    ),
                    border: Border.all(color: colors.primary, width: 2),
                    borderRadius: BorderRadius.circular(WkdShape.large),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Symbols.upload,
                          size: WkdSpace.s12,
                          color: colors.onPrimaryContainer,
                        ),
                        const SizedBox(height: WkdSpace.s2),
                        Text(
                          widget.hint ??
                              AppLocalizations.of(context)!.uploadDrop,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: colors.onPrimaryContainer),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Opacity of the hint, which covers the area while files are dragged.
const double _hintOpacity = 0.92;

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Bar and text with the [used] share of the [total] bytes of a storage.
class UsageBar extends StatelessWidget {
  /// Used bytes.
  final int used;

  /// All bytes.
  final int total;

  /// Color of the bar, by default the one of the theme.
  final Color? color;

  /// Initializes the bar.
  const UsageBar({
    super.key,
    required this.used,
    required this.total,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    var share = total == 0 ? 0.0 : used / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: WkdSpace.s1),
        LinearProgressIndicator(value: share, color: color),
        const SizedBox(height: WkdSpace.s1),
        Text(
          AppLocalizations.of(context)!.storageUsage(
            _formatBytes(used),
            _formatBytes(total),
            (share * 100).toStringAsFixed(1),
          ),
        ),
      ],
    );
  }

  String _formatBytes(int bytes) {
    var gb = bytes / (1024 * 1024 * 1024);
    return gb >= 1024
        ? '${(gb / 1024).toStringAsFixed(2)} TB'
        : '${gb.toStringAsFixed(1)} GB';
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/key_hint.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Card of the upload page, which starts one way to upload files.
class UploadOptionCard extends StatelessWidget {
  /// Icon of the way.
  final IconData icon;

  /// Name of the way.
  final String title;

  /// Short explanation.
  final String info;

  /// Keys of its shortcut.
  final String keys;

  /// Starts the way.
  final VoidCallback onPressed;

  /// Initializes the card.
  const UploadOptionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.info,
    required this.keys,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    return Semantics(
      button: true,
      child: Material(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(WkdShape.medium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(WkdSpace.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: colors.onSurfaceVariant),
                    const Spacer(),
                    KeyHint(keys),
                  ],
                ),
                const SizedBox(height: WkdSpace.s3),
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: WkdSpace.s1),
                Text(
                  info,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/theme/wkd_status_colors.dart';

/// Banner, which warns of a lasting problem or of the effects of a setting.
class WarningBanner extends StatelessWidget {
  /// The warning.
  final String text;

  /// Whether something does not work, which is shown in the color of errors.
  final bool isProblem;

  /// Initializes the banner.
  const WarningBanner({super.key, required this.text, this.isProblem = true});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var colors = theme.colorScheme;
    var status = isProblem ? null : theme.extension<WkdStatusColors>();
    var color = status?.warningContainer ?? colors.errorContainer;
    var onColor = status?.onWarningContainer ?? colors.onErrorContainer;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        WkdSpace.s4 * 1.25,
        WkdSpace.s1,
        WkdSpace.s4 * 1.25,
        WkdSpace.s2,
      ),
      padding: const EdgeInsets.all(WkdSpace.s3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(WkdShape.medium),
      ),
      child: Row(
        children: [
          Icon(Symbols.warning, fill: 1, color: onColor),
          const SizedBox(width: WkdSpace.s3),
          Expanded(
            child: Text(text, style: TextStyle(color: onColor)),
          ),
        ],
      ),
    );
  }
}

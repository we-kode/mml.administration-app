import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_shape.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Banner above a list, which warns of a lasting problem.
class WarningBanner extends StatelessWidget {
  /// The warning.
  final String text;

  /// Initializes the banner.
  const WarningBanner({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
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
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(WkdShape.medium),
      ),
      child: Row(
        children: [
          Icon(Symbols.warning, fill: 1, color: colors.onErrorContainer),
          const SizedBox(width: WkdSpace.s3),
          Expanded(
            child: Text(text, style: TextStyle(color: colors.onErrorContainer)),
          ),
        ],
      ),
    );
  }
}

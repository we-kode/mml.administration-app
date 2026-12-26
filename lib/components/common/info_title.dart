import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/info_tooltip.dart';

/// A title followed by an info icon, which shows the [info] on hover or tap.
class InfoTitle extends StatelessWidget {
  /// The title text.
  final String title;

  /// The explanation shown by the info icon.
  final String info;

  /// Style of the title.
  final TextStyle? style;

  /// Initializes the instance.
  const InfoTitle({
    super.key,
    required this.title,
    required this.info,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(child: Text(title, style: style)),
        InfoTooltip(message: info),
      ],
    );
  }
}

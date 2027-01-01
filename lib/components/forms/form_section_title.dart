import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/info_tooltip.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Title of a section of a form or of the settings, with an optional [info]
/// icon. All sections share its look and spacing.
class FormSectionTitle extends StatelessWidget {
  /// The title.
  final String title;

  /// Explanation of the section, shown by the info icon.
  final String? info;

  /// Initializes the title.
  const FormSectionTitle(this.title, {super.key, this.info});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: WkdSpace.s4, bottom: WkdSpace.s2),
      child: Row(
        children: [
          Flexible(
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          if (info != null) InfoTooltip(message: info!),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// Explanation of a part of the AI settings.
class AiSettingsInfo extends StatelessWidget {
  /// The explanation.
  final String text;

  /// Initializes the text.
  const AiSettingsInfo(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

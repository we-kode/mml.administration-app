import 'package:material_ui/material_ui.dart';

/// Explanation of a part of the statistics.
class StatisticsHint extends StatelessWidget {
  /// The explanation.
  final String text;

  /// Initializes the hint.
  const StatisticsHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

import 'package:material_ui/material_ui.dart';

/// Card of a section of the statistics screen with the title on the left,
/// the controls on the right and the content below.
class StatisticsSection extends StatelessWidget {
  /// Title of the section.
  final String title;

  /// Controls shown on the right of the title, e.g. to switch the metric.
  final List<Widget> actions;

  /// Content of the section.
  final Widget child;

  /// Initializes the section.
  const StatisticsSection({
    super.key,
    required this.title,
    this.actions = const [],
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                for (var action in actions) ...[
                  const SizedBox(width: 12),
                  action,
                ],
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

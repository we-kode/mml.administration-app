import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/theme/wkd_space.dart';

/// Card of a section of the statistics screen with the title on the left,
/// the controls on the right and the content below. The controls move below
/// the title, if both do not fit next to each other.
class StatisticsSection extends StatelessWidget {
  /// Title of the section or null, if the heading of its group names it.
  final String? title;

  /// Controls shown on the right of the title, e.g. to switch the metric.
  final List<Widget> actions;

  /// Content of the section.
  final Widget child;

  /// Initializes the section.
  const StatisticsSection({
    super.key,
    this.title,
    this.actions = const [],
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(WkdSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null || actions.isNotEmpty) ...[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: WkdSpace.s3,
                runSpacing: WkdSpace.s2,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  if (actions.isNotEmpty)
                    Wrap(
                      spacing: WkdSpace.s3,
                      runSpacing: WkdSpace.s2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: actions,
                    ),
                ],
              ),
              const SizedBox(height: WkdSpace.s4),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

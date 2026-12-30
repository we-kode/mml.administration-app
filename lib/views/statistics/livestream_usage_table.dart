import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/mouse_drag_scroll.dart';
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';

/// Table of the usage of the livestreams.
class LivestreamUsageTable extends StatelessWidget {
  /// View model of the statistics.
  final StatisticsViewModel vm;

  /// Initializes the widget.
  const LivestreamUsageTable({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    var l = vm.locales;
    var header = Theme.of(context).textTheme.labelLarge;
    Widget cell(String value, [String? exact]) => Padding(
      padding: const EdgeInsets.symmetric(
        vertical: WkdSpace.s2,
        horizontal: WkdSpace.s1,
      ),
      child: exact == null || exact == value
          ? Text(value, textAlign: TextAlign.end)
          : Tooltip(
              message: exact,
              child: Text(value, textAlign: TextAlign.end),
            ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        var table = Table(
          defaultColumnWidth: constraints.maxWidth < 1000
              ? const IntrinsicColumnWidth()
              : const MaxColumnWidth(FlexColumnWidth(), IntrinsicColumnWidth()),
          columnWidths: constraints.maxWidth < 1000
              ? null
              : const {0: FlexColumnWidth(2)},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                for (var title in [
                  l.displayName,
                  l.livestreamPeak,
                  l.livestreamAverageListeners,
                  l.livestreamClientsPerDay,
                  l.livestreamTimePerClient,
                  l.livestreamHlsShare,
                  l.livestreamAvailability,
                ])
                  Padding(
                    padding: const EdgeInsets.all(WkdSpace.s1),
                    child: Text(
                      title,
                      style: header,
                      textAlign: title == l.displayName
                          ? TextAlign.start
                          : TextAlign.end,
                    ),
                  ),
              ],
            ),
            for (var usage in vm.livestreams)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: WkdSpace.s2,
                      horizontal: WkdSpace.s1,
                    ),
                    child: Text(usage.name ?? l.livestreamDeleted),
                  ),
                  cell(
                    l.shortNumber(usage.peakListeners),
                    l.number(usage.peakListeners),
                  ),
                  cell(
                    l.number(usage.averageListeners),
                    l.number(usage.averageListeners, decimals: 1),
                  ),
                  cell(
                    l.number(usage.averageClientsPerDay),
                    l.number(usage.averageClientsPerDay, decimals: 1),
                  ),
                  cell(
                    l.shortDuration(usage.averageMinutesPerClient * 60),
                    l.duration(usage.averageMinutesPerClient * 60),
                  ),
                  cell(l.percent(usage.fallbackShare)),
                  cell(l.percent(usage.availability)),
                ],
              ),
          ],
        );
        return constraints.maxWidth < 1000
            ? MouseDragScroll(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: table,
                ),
              )
            : table;
      },
    );
  }
}

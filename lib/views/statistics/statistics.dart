import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/mouse_drag_scroll.dart';
import 'package:mml_admin/components/common/responsive_grid.dart';
import 'package:mml_admin/components/lists/async_content.dart';
import 'package:mml_admin/components/filter/date_range_dialog.dart';
import 'package:mml_admin/components/statistics/statistics_section.dart';
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/theme/wkd_chart_colors.dart';
import 'package:mml_admin/theme/wkd_space.dart';
import 'package:mml_admin/types/statistics/statistics_range.dart';
import 'package:mml_admin/view_models/main/page_header.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
import 'package:mml_admin/views/statistics/client_statistics_view.dart';
import 'package:mml_admin/views/statistics/listening_statistics.dart';
import 'package:mml_admin/views/statistics/livestream_usage_table.dart';
import 'package:mml_admin/views/statistics/statistics_hint.dart';
import 'package:mml_admin/views/statistics/statistics_kpis.dart';
import 'package:provider/provider.dart';

/// Screen with the anonymous listening statistics of a period. The export
/// is shown in the page header of the main screen.
class StatisticsScreen extends StatefulWidget {
  /// Initializes the screen.
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  PageHeaderViewModel? _header;

  /// Headings of the groups of sections, to which the chips jump.
  final Map<String, GlobalKey> _groups = {};

  /// Heading of the group shown at the top, whose chip is marked.
  final ValueNotifier<String?> _active = ValueNotifier(null);

  bool _jumping = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _header = Provider.of<PageHeaderViewModel?>(context, listen: false);
  }

  @override
  void dispose() {
    _header?.hide(this);
    _active.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChangeNotifierProvider<StatisticsViewModel>(
        create: (context) => StatisticsViewModel(),
        builder: (context, _) {
          var vm = Provider.of<StatisticsViewModel>(context, listen: false);
          return AsyncContent(
            load: () => vm.init(context),
            builder: (context, result) {
              return Consumer<StatisticsViewModel>(
                builder: (context, vm, _) {
                  var export = _exportButton(vm);
                  // The period stands in the page header in place of the
                  // search, like the search of the lists.
                  _header?.show(
                    this,
                    content: Center(child: _rangeControls(context, vm)),
                    actions: [export],
                  );
                  return Column(
                    children: [
                      if (_header == null) _rangeBar(context, vm, export),
                      if (vm.loading) const LinearProgressIndicator(),
                      Expanded(child: _content(context, vm)),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _exportButton(StatisticsViewModel vm) => Builder(
    builder: (buttonContext) => IconButton(
      icon: const Icon(Symbols.download),
      tooltip: vm.locales.export,
      onPressed: vm.summary == null || !vm.canExport
          ? null
          : () => _showExportMenu(buttonContext, vm),
    ),
  );

  /// Bar to select the range of the period, followed by the shown period,
  /// which selects a custom range, and the [export] button, if the page
  /// header does not show it.
  Widget _rangeBar(
    BuildContext context,
    StatisticsViewModel vm,
    Widget? export,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s6,
        WkdSpace.s2,
        WkdSpace.s6,
        WkdSpace.s2,
      ),
      child: Row(
        children: [
          Expanded(child: _rangeControls(context, vm)),
          ?export,
        ],
      ),
    );
  }

  /// Creates the choice of the period and the shown period, which scroll
  /// sideways in narrow windows.
  Widget _rangeControls(BuildContext context, StatisticsViewModel vm) {
    var locales = vm.locales;
    return MouseDragScroll(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: WkdSpace.s3,
          children: [
            SegmentedButton<StatisticsRange>(
              showSelectedIcon: false,
              segments: [
                for (var range in StatisticsRange.values)
                  ButtonSegment(
                    value: range,
                    label: Text(locales.range(range)),
                  ),
              ],
              selected: {vm.range},
              onSelectionChanged: (ranges) =>
                  _selectRange(context, vm, ranges.single),
            ),
            TextButton.icon(
              onPressed: () =>
                  _selectRange(context, vm, StatisticsRange.custom),
              icon: const Icon(Symbols.calendar_today),
              label: Text(vm.period.label(locales.localeName)),
            ),
          ],
        ),
      ),
    );
  }

  /// Shows the export formats below the export button of [context].
  Future<void> _showExportMenu(
    BuildContext context,
    StatisticsViewModel vm,
  ) async {
    var box = context.findRenderObject() as RenderBox;
    var overlay =
        Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
    var position = RelativeRect.fromRect(
      Rect.fromPoints(
        box.localToGlobal(box.size.bottomLeft(Offset.zero), ancestor: overlay),
        box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );
    var pdf = await showMenu<bool>(
      context: context,
      position: position,
      items: [
        PopupMenuItem(
          value: true,
          child: ListTile(
            leading: const Icon(Symbols.picture_as_pdf),
            title: Text(vm.locales.exportPdf),
          ),
        ),
        PopupMenuItem(
          value: false,
          child: ListTile(
            leading: const Icon(Symbols.table),
            title: Text(vm.locales.exportCsv),
          ),
        ),
      ],
    );
    if (pdf != null && context.mounted) {
      await vm.export(pdf: pdf);
    }
  }

  Widget _content(BuildContext context, StatisticsViewModel vm) {
    var summary = vm.summary;
    if (summary == null) {
      return const SizedBox.shrink();
    }

    var locales = vm.locales;
    var groups = [
      (locales.statisticsOverview, Symbols.dashboard),
      (locales.statisticsListening, Symbols.headphones),
      if (vm.clients != null) (locales.statisticsClients, Symbols.devices),
      if (vm.livestreams.isNotEmpty)
        (locales.statisticsLivestreams, Symbols.sensors),
      (locales.unplayedRecords, Symbols.music_off),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        var width = constraints.maxWidth - 2 * WkdSpace.s6;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Jumps to the groups of sections.
            MouseDragScroll(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                // Like the filter chips of the lists below the page header.
                padding: const EdgeInsets.fromLTRB(
                  WkdSpace.s6,
                  WkdSpace.s1,
                  WkdSpace.s6,
                  WkdSpace.s2,
                ),
                child: ValueListenableBuilder(
                  valueListenable: _active,
                  builder: (context, active, _) => Row(
                    spacing: WkdSpace.s2,
                    children: [
                      for (var (title, icon) in groups)
                        ChoiceChip(
                          avatar: Icon(icon),
                          label: Text(title),
                          showCheckmark: false,
                          selected: title == (active ?? groups.first.$1),
                          onSelected: (_) => _jump(title),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            // All groups are built, so the chips can jump to each of them.
            Expanded(
              child: NotificationListener<ScrollUpdateNotification>(
                onNotification: (notification) {
                  _markActive(notification, [for (var g in groups) g.$1]);
                  return false;
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    WkdSpace.s6,
                    0,
                    WkdSpace.s6,
                    WkdSpace.s6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _heading(context, locales.statisticsOverview),
                      ResponsiveGrid(
                        width: width,
                        minWidth: _kpiWidth,
                        gap: WkdSpace.s4,
                        children: statisticsKpis(
                          vm,
                          summary.current,
                          summary.previous,
                        ),
                      ),
                      ..._sections(context, vm, width),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Heading of the group of sections with the [title] and an optional
  /// [hint], to which the chip of the group jumps.
  Widget _heading(BuildContext context, String title, {String? hint}) {
    return Padding(
      key: _groups.putIfAbsent(title, GlobalKey.new),
      padding: const EdgeInsets.only(top: WkdSpace.s6, bottom: WkdSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: WkdSpace.s1,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (hint != null) StatisticsHint(hint),
        ],
      ),
    );
  }

  /// Groups of sections below the key figures.
  List<Widget> _sections(
    BuildContext context,
    StatisticsViewModel vm,
    double width,
  ) {
    var locales = vm.locales;
    var chart = WkdChartColors.of(context);
    const gap = SizedBox(height: WkdSpace.s6);
    return [
      _heading(
        context,
        locales.statisticsListening,
        hint: locales.sharedHint(vm.clients?.sharingShare),
      ),
      if (vm.isEmpty)
        _empty(context, vm)
      else
        ListeningStatistics(vm: vm, width: width),
      if (vm.clients case var clients?) ...[
        _heading(
          context,
          locales.statisticsClients,
          hint: ClientStatisticsView.countedSince(locales, clients),
        ),
        ResponsiveGrid(
          width: width,
          minWidth: _kpiWidth,
          gap: WkdSpace.s4,
          children: ClientStatisticsView.kpis(locales, clients, chart),
        ),
        gap,
        ResponsiveGrid(
          width: width,
          minWidth: ListeningStatistics.minWidth,
          gap: WkdSpace.s6,
          children: [
            StatisticsSection(
              title: locales.clientsCourse,
              child: ClientStatisticsView(
                statistics: clients,
                yearly: vm.period.yearly,
              ),
            ),
            StatisticsSection(
              title: locales.clientsChanges,
              child: ClientStatisticsView(
                statistics: clients,
                yearly: vm.period.yearly,
                changes: true,
              ),
            ),
          ],
        ),
      ],
      if (vm.livestreams.isNotEmpty) ...[
        _heading(context, locales.statisticsLivestreams),
        StatisticsSection(child: LivestreamUsageTable(vm: vm)),
      ],
      _heading(context, locales.unplayedRecords, hint: locales.unplayedHint),
      StatisticsSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var record in vm.unplayed.whereType<Record>())
              ListTile(
                dense: true,
                leading: const Icon(Symbols.music_off),
                title: Text(record.title ?? locales.unknown),
                subtitle: record.artist == null ? null : Text(record.artist!),
              ),
            if (vm.unplayed.length < vm.unplayedCount)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: vm.loadMoreUnplayed,
                  child: Text(locales.loadMore),
                ),
              ),
          ],
        ),
      ),
    ];
  }

  /// Scrolls to the group with the [title] and marks its chip.
  Future<void> _jump(String title) async {
    var target = _groups[title]?.currentContext;
    if (target == null) {
      return;
    }

    _active.value = title;
    _jumping = true;
    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
    _jumping = false;
  }

  // the last group, whose heading reached the top; at the end of the page
  // the last group, whose heading is visible
  void _markActive(ScrollUpdateNotification notification, List<String> titles) {
    var viewport = notification.context?.findRenderObject();
    if (_jumping || viewport is! RenderBox || notification.depth != 0) {
      return;
    }

    var top = viewport.localToGlobal(Offset.zero).dy;
    var atEnd = notification.metrics.extentAfter < 1;
    var limit = atEnd ? top + viewport.size.height : top + WkdSpace.s8;
    String? active;
    for (var title in titles) {
      var heading = _groups[title]?.currentContext?.findRenderObject();
      if (heading is RenderBox &&
          heading.localToGlobal(Offset.zero).dy <= limit) {
        active = title;
      }
    }
    _active.value = active ?? titles.first;
  }

  Widget _empty(BuildContext context, StatisticsViewModel vm) {
    var colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WkdSpace.s8),
      child: Column(
        children: [
          Icon(
            Symbols.bar_chart,
            size: WkdSpace.s12,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: WkdSpace.s3),
          Text(
            vm.locales.statisticsEmpty,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Future<void> _selectRange(
    BuildContext context,
    StatisticsViewModel vm,
    StatisticsRange range,
  ) async {
    if (range != StatisticsRange.custom) {
      await vm.selectRange(range);
      return;
    }

    var selected = await showDateRangeDialog(
      context,
      initial: DateTimeRange(start: vm.period.from, end: vm.period.to),
    );
    if (selected != null) {
      await vm.selectDays(selected.start, selected.end);
    }
  }
}

/// Smallest width of a key figure tile (13rem).
const double _kpiWidth = WkdSpace.s4 * 13;

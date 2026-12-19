import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/date_range_dialog.dart';
import 'package:mml_admin/components/genre_trend_chart.dart';
import 'package:mml_admin/components/heatmap_grid.dart';
import 'package:mml_admin/components/horizontal_spacer.dart';
import 'package:mml_admin/components/kpi_tile.dart';
import 'package:mml_admin/components/progress_indicator.dart';
import 'package:mml_admin/components/section_dropdown.dart';
import 'package:mml_admin/components/statistics_section.dart';
import 'package:mml_admin/components/timeline_chart.dart';
import 'package:mml_admin/components/top_list.dart';
import 'package:mml_admin/components/trend_list.dart';
import 'package:mml_admin/extensions/statistics_labels.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/models/record.dart';
import 'package:mml_admin/models/statistics/statistics_kpis.dart';
import 'package:mml_admin/models/statistics/statistics_report.dart';
import 'package:mml_admin/services/messenger.dart';
import 'package:mml_admin/services/router.dart';
import 'package:mml_admin/services/statistics_export.dart';
import 'package:mml_admin/types/heatmap_layout.dart';
import 'package:mml_admin/types/statistics_dimension.dart';
import 'package:mml_admin/types/statistics_metric.dart';
import 'package:mml_admin/types/statistics_range.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
import 'package:mml_admin/views/statistics/client_statistics_view.dart';
import 'package:provider/provider.dart';

/// Screen with the anonymous listening statistics of a period.
class StatisticsScreen extends StatelessWidget {
  /// Initializes the screen.
  const StatisticsScreen({super.key});

  static final MessengerService _messengerService =
      MessengerService.getInstance();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChangeNotifierProvider<StatisticsViewModel>(
        create: (context) => StatisticsViewModel(),
        builder: (context, _) {
          var vm = Provider.of<StatisticsViewModel>(context, listen: false);
          return FutureBuilder(
            future: vm.init(context),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return Consumer<StatisticsViewModel>(
                builder: (context, vm, _) => Column(
                  children: [
                    _header(context, vm),
                    if (vm.loading) const LinearProgressIndicator(),
                    Expanded(child: _content(context, vm)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context, StatisticsViewModel vm) {
    var locales = vm.locales;
    var colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Chip(
                    side: BorderSide.none,
                    backgroundColor: colors.surfaceContainerHighest,
                    avatar: Icon(
                      Symbols.calendar_today,
                      color: colors.onSurfaceVariant,
                    ),
                    label: Text(vm.period.label(locales.localeName)),
                  ),
                  for (var range in StatisticsRange.values) ...[
                    horizontalSpacer,
                    _rangeChip(context, vm, range),
                  ],
                ],
              ),
            ),
          ),
          Builder(
            builder: (buttonContext) => IconButton(
              icon: const Icon(Symbols.download),
              tooltip: locales.export,
              onPressed: vm.summary == null || !vm.canExport
                  ? null
                  : () => _showExportMenu(buttonContext, vm),
            ),
          ),
        ],
      ),
    );
  }

  /// Creates a chip, which selects the [range], in the style of the tag
  /// filters of the lists.
  Widget _rangeChip(
    BuildContext context,
    StatisticsViewModel vm,
    StatisticsRange range,
  ) {
    var colors = Theme.of(context).colorScheme;
    var isActive = vm.range == range;
    var activeColor = colors.onPrimaryContainer;
    return InputChip(
      label: Text(vm.locales.range(range)),
      labelStyle: isActive ? TextStyle(color: activeColor) : null,
      side: BorderSide.none,
      backgroundColor: isActive
          ? colors.primaryContainer
          : colors.surfaceContainerHighest,
      avatar: Icon(switch (range) {
        StatisticsRange.custom => Symbols.date_range,
        StatisticsRange.years => Symbols.calendar_month,
        _ => Symbols.history,
      }, color: isActive ? activeColor : colors.onSurfaceVariant),
      onPressed: () => _selectRange(context, vm, range),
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
      await _export(context, vm, pdf: pdf);
    }
  }

  Widget _content(BuildContext context, StatisticsViewModel vm) {
    var locales = vm.locales;
    var summary = vm.summary;
    if (summary == null) {
      return const SizedBox.shrink();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: _kpis(vm, summary.current, summary.previous),
        ),
        const SizedBox(height: 24),
        if (vm.isEmpty)
          _empty(context, vm)
        else ...[
          StatisticsSection(
            title: locales.timeline,
            actions: [
              _metricSelector(
                vm,
                StatisticsViewModel.courseMetrics,
                vm.timelineMetric,
                vm.selectTimelineMetric,
              ),
            ],
            child: TimelineChart(
              period: vm.period,
              points: vm.timelinePoints,
              metric: vm.timelineMetric,
            ),
          ),
          const SizedBox(height: 24),
          StatisticsSection(
            title: locales.peakTimes,
            actions: [
              SectionDropdown<HeatmapLayout>(
                values: HeatmapLayout.values,
                selected: vm.layout,
                label: locales.layout,
                onSelected: (layout) =>
                    vm.selectHeatmap(layout, vm.heatmapMetric),
              ),
              _metricSelector(
                vm,
                StatisticsViewModel.courseMetrics,
                vm.heatmapMetric,
                (metric) => vm.selectHeatmap(vm.layout, metric),
              ),
            ],
            child: HeatmapGrid(
              cells: vm.heatmap,
              layout: vm.layout,
              metric: vm.heatmapMetric,
            ),
          ),
          const SizedBox(height: 24),
          StatisticsSection(
            title: locales.topLists,
            actions: [
              SectionDropdown<StatisticsDimension>(
                values: StatisticsDimension.values,
                selected: vm.dimension,
                label: locales.dimension,
                onSelected: (dimension) =>
                    vm.selectTop(dimension, vm.topMetric),
              ),
              _metricSelector(
                vm,
                StatisticsViewModel.topMetrics,
                vm.topMetric,
                (metric) => vm.selectTop(vm.dimension, metric),
              ),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (vm.topMetric == StatisticsMetric.skipRate) ...[
                  _hint(
                    context,
                    locales.skipRateHint(StatisticsViewModel.minRatePlays),
                  ),
                  const SizedBox(height: 8),
                ],
                vm.top.isEmpty
                    ? Text(locales.statisticsEmpty)
                    : TopList(items: vm.top, metric: vm.topMetric),
              ],
            ),
          ),
          const SizedBox(height: 24),
          StatisticsSection(
            title: locales.trendsTitle,
            actions: [
              SectionDropdown<StatisticsDimension>(
                values: StatisticsDimension.values,
                selected: vm.trendDimension,
                label: locales.dimension,
                onSelected: vm.selectTrends,
              ),
            ],
            child: TrendList(trends: vm.trends),
          ),
          if (vm.genreTrend.genres.isNotEmpty) ...[
            const SizedBox(height: 24),
            StatisticsSection(
              title: locales.genreTrendTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _hint(
                    context,
                    locales.genreTrendHint(locales.bucket(vm.genreBucket)),
                  ),
                  const SizedBox(height: 12),
                  GenreTrendChart(
                    trend: vm.genreTrend,
                    dateFormat: locales.bucketFormat(vm.genreBucket),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          StatisticsSection(
            title: locales.discoveredTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _hint(
                  context,
                  summary.current.discoveredRecords == null
                      ? locales.discoveredUnknown
                      : locales.discoveredHint,
                ),
                if (vm.discovered.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  TopList(items: vm.discovered, metric: StatisticsMetric.plays),
                ],
              ],
            ),
          ),
        ],
        if (vm.clients case var clients?) ...[
          const SizedBox(height: 24),
          StatisticsSection(
            title: locales.statisticsClients,
            child: ClientStatisticsView(
              statistics: clients,
              yearly: vm.period.yearly,
            ),
          ),
        ],
        if (vm.livestreams.isNotEmpty) ...[
          const SizedBox(height: 24),
          StatisticsSection(
            title: locales.statisticsLivestreams,
            child: _livestreams(context, vm),
          ),
        ],
        const SizedBox(height: 24),
        StatisticsSection(
          title: '${locales.unplayedRecords} (${vm.unplayedCount})',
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
      ],
    );
  }

  List<Widget> _kpis(
    StatisticsViewModel vm,
    StatisticsKpis current,
    StatisticsKpis previous,
  ) {
    var l = vm.locales;
    String? change(num now, num before) {
      var value = l.change(now, before);
      return value == null ? null : l.comparedToPrevious(value);
    }

    var online = vm.onlineClients;
    return [
      if (online != null)
        KpiTile(
          icon: Symbols.wifi_tethering,
          label: l.kpiOnlineNow,
          description: l.kpiOnlineNowInfo,
          value: l.number(online.length),
          note: l.kpiListeningNow(online.values.where((l) => l).length),
        ),
      KpiTile(
        icon: Symbols.play_circle,
        label: l.kpiPlays,
        description: l.kpiPlaysInfo,
        value: l.shortNumber(current.plays),
        exact: l.number(current.plays),
        note: change(current.plays, previous.plays),
      ),
      KpiTile(
        icon: Symbols.schedule,
        label: l.kpiListeningTime,
        description: l.kpiListeningTimeInfo,
        value: l.shortDuration(current.listenedSeconds),
        exact: l.duration(current.listenedSeconds),
        note: change(current.listenedSeconds, previous.listenedSeconds),
      ),
      KpiTile(
        icon: Symbols.timer,
        label: l.kpiAveragePlay,
        description: l.kpiAveragePlayInfo,
        value: l.duration(current.averageSeconds),
        note: change(current.averageSeconds, previous.averageSeconds),
      ),
      KpiTile(
        icon: Symbols.check_circle,
        label: l.kpiCompleted,
        description: l.kpiCompletedInfo,
        value: l.percent(current.completionRate),
        note: change(current.completionRate, previous.completionRate),
      ),
      KpiTile(
        icon: Symbols.skip_next,
        label: l.kpiSkipped,
        description: l.kpiSkippedInfo,
        value: l.percent(current.skipRate),
        note: change(current.skipRate, previous.skipRate),
      ),
      KpiTile(
        icon: Symbols.group,
        label: l.kpiListeners,
        description: l.kpiListenersInfo,
        value: l.listeners(current.averageActiveListeners),
        note: change(
          current.averageActiveListeners,
          previous.averageActiveListeners,
        ),
      ),
      KpiTile(
        icon: Symbols.library_music,
        label: l.kpiDistinctRecords,
        description: l.kpiDistinctRecordsInfo,
        value: l.number(current.distinctRecords),
        note: '${l.kpiCoverage}: ${l.percent(current.coverage)}',
      ),
      KpiTile(
        icon: Symbols.leaderboard,
        label: l.kpiTopTenShare,
        description: l.kpiTopTenShareInfo,
        value: l.percent(current.topTenShare),
        note:
            change(current.topTenShare, previous.topTenShare) ??
            l.kpiTopTenShareNote,
      ),
      KpiTile(
        icon: Symbols.new_releases,
        label: l.discoveredTitle,
        description: l.kpiDiscoveredInfo,
        value: current.discoveredRecords == null
            ? '–'
            : l.number(current.discoveredRecords!),
        note:
            current.discoveredRecords == null ||
                previous.discoveredRecords == null
            ? null
            : change(current.discoveredRecords!, previous.discoveredRecords!),
      ),
      KpiTile(
        icon: Symbols.sensors,
        label: l.kpiLivestreamTime,
        description: l.kpiLivestreamTimeInfo,
        value: l.shortDuration(current.livestreamSeconds),
        exact: l.duration(current.livestreamSeconds),
        note: change(current.livestreamSeconds, previous.livestreamSeconds),
      ),
    ];
  }

  Widget _livestreams(BuildContext context, StatisticsViewModel vm) {
    var l = vm.locales;
    var header = Theme.of(context).textTheme.labelLarge;
    Widget cell(String value, [String? exact]) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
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
                    padding: const EdgeInsets.all(4),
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
                      vertical: 6,
                      horizontal: 4,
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
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: table,
              )
            : table;
      },
    );
  }

  Widget _hint(BuildContext context, String text) => Text(
    text,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );

  Widget _metricSelector(
    StatisticsViewModel vm,
    List<StatisticsMetric> metrics,
    StatisticsMetric selected,
    void Function(StatisticsMetric) onSelected,
  ) {
    return SegmentedButton<StatisticsMetric>(
      showSelectedIcon: false,
      segments: [
        for (var metric in metrics)
          ButtonSegment(value: metric, label: Text(vm.locales.metric(metric))),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onSelected(selection.first),
    );
  }

  Widget _empty(BuildContext context, StatisticsViewModel vm) {
    var colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(Symbols.bar_chart, size: 48, color: colors.onSurfaceVariant),
          const SizedBox(height: 12),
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

  Future<void> _export(
    BuildContext context,
    StatisticsViewModel vm, {
    required bool pdf,
  }) async {
    var locales = vm.locales;
    showProgressIndicator();
    Uint8List? bytes;
    StatisticsReport? report;
    try {
      report = await vm.report();
      bytes = pdf
          ? await StatisticsExport.pdfInBackground(
              locales,
              report,
              lightColorScheme,
            )
          : StatisticsExport(locales).csv(report);
    } on DioException {
      // Errors of the requests are shown by the api service.
    } catch (e) {
      _messengerService.showMessage(
        _messengerService.unexpectedError(e.toString()),
      );
    } finally {
      RouterService.getInstance().navigatorKey.currentState!.pop();
    }

    if (bytes == null || report == null) {
      return;
    }

    var name =
        '${locales.statistics}_${report.period.label(locales.localeName)}'
            .replaceAll(RegExp(r'[^\p{L}\p{N}_-]+', unicode: true), '_');
    var location = await getSaveLocation(
      suggestedName: '$name.${pdf ? 'pdf' : 'csv'}',
    );
    if (location == null) {
      return;
    }

    await XFile.fromData(bytes).saveTo(location.path);
    _messengerService.showMessage(locales.exportSaved);
  }
}

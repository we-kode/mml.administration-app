part of 'statistics.dart';

extension _StatisticsSections on _StatisticsScreenState {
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
          if (hint != null) _hint(context, hint),
        ],
      ),
    );
  }

  /// Places the [children] in as many columns of at least [minWidth] as fit
  /// into the [width].
  Widget _grid(
    double width,
    double minWidth,
    double gap,
    List<Widget> children,
  ) {
    var columns = ((width + gap) / (minWidth + gap)).floor().clamp(1, 99);
    var itemWidth = (width - gap * (columns - 1)) / columns;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (var child in children) SizedBox(width: itemWidth, child: child),
      ],
    );
  }

  /// Places the [sections] in as many columns as fit into the [width], each
  /// into the column with the smallest estimated height so far, so columns of
  /// different heights do not leave gaps. The weight of a section estimates
  /// its height.
  Widget _masonry(double width, List<(Widget, double)> sections) {
    const gap = WkdSpace.s6;
    var count = ((width + gap) / (_sectionWidth + gap)).floor().clamp(1, 99);
    var columns = [for (var i = 0; i < count; i++) <Widget>[]];
    var heights = List.filled(count, 0.0);
    for (var (section, weight) in sections) {
      var column = heights.indexOf(heights.reduce((a, b) => a < b ? a : b));
      columns[column].add(section);
      heights[column] += weight;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: gap,
      children: [
        for (var column in columns)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: column,
            ),
          ),
      ],
    );
  }

  List<Widget> _sections(
    BuildContext context,
    StatisticsViewModel vm,
    int? discoveredRecords,
    double width,
  ) {
    var locales = vm.locales;
    const gap = SizedBox(height: WkdSpace.s6);
    Widget grid(List<Widget> children) =>
        _grid(width, _sectionWidth, WkdSpace.s6, children);
    var peakTimes = StatisticsSection(
      title: locales.peakTimes,
      actions: [
        SectionDropdown<HeatmapLayout>(
          width: _dropdownWidth,
          values: HeatmapLayout.values,
          selected: vm.layout,
          label: locales.layout,
          onSelected: (layout) => vm.selectHeatmap(layout, vm.heatmapMetric),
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
    );
    var topLists = StatisticsSection(
      title: locales.topLists,
      actions: [
        SectionDropdown<StatisticsDimension>(
          width: _dropdownWidth,
          values: StatisticsDimension.values,
          selected: vm.dimension,
          label: locales.dimension,
          onSelected: (dimension) => vm.selectTop(dimension, vm.topMetric),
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
            const SizedBox(height: WkdSpace.s2),
          ],
          vm.top.isEmpty
              ? Text(locales.statisticsEmpty)
              : TopList(
                  items: vm.top,
                  metric: vm.topMetric,
                  total: vm.topMetric == StatisticsMetric.time
                      ? vm.summary?.current.listenedSeconds ?? 0
                      : vm.summary?.current.plays ?? 0,
                ),
        ],
      ),
    );
    var trends = StatisticsSection(
      title: locales.trendsTitle,
      actions: [
        SectionDropdown<StatisticsDimension>(
          width: _dropdownWidth,
          values: StatisticsDimension.values,
          selected: vm.trendDimension,
          label: locales.dimension,
          onSelected: vm.selectTrends,
        ),
      ],
      child: TrendList(trends: vm.trends),
    );
    var discovered = StatisticsSection(
      title: locales.discoveredTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _hint(
            context,
            discoveredRecords == null
                ? locales.discoveredUnknown
                : locales.discoveredHint,
          ),
          if (vm.discovered.isNotEmpty) ...[
            const SizedBox(height: WkdSpace.s2),
            TopList(
              items: vm.discovered,
              metric: StatisticsMetric.plays,
              total: vm.summary?.current.plays ?? 0,
            ),
          ],
        ],
      ),
    );

    var chart = WkdChartColors.of(context);
    var kpis = vm.summary?.current;
    var outcome = StatisticsSection(
      title: locales.playOutcome,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _hint(context, locales.playOutcomeHint),
          const SizedBox(height: WkdSpace.s3),
          DonutChart(
            sharesOnly: true,
            parts: [
              (
                label: locales.playCompleted,
                value: kpis?.completedPlays ?? 0,
                color: chart[0],
              ),
              (
                label: locales.playSkipped,
                value: kpis?.skips ?? 0,
                color: chart[1],
              ),
              (
                label: locales.playAborted,
                value: kpis?.abortedPlays ?? 0,
                color: chart[2],
              ),
            ],
          ),
        ],
      ),
    );

    return [
      _heading(
        context,
        locales.statisticsListening,
        hint: locales.sharedHint(vm.clients?.sharingShare),
      ),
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
        gap,
        _masonry(width, [
          (peakTimes, 1.0),
          (topLists, 1.3),
          (outcome, 0.6),
          (trends, 0.9),
          if (vm.genre case var genre?)
            (
              StatisticsSection(
                title: locales.genreTrendTitle,
                actions: [
                  SectionDropdown<StatisticsGenreSeries>(
                    width: _dropdownWidth,
                    values: vm.genreTrend.genres,
                    selected: genre,
                    label: (g) =>
                        '${g.name} · ${locales.percent(vm.genreTrend.totalShare(g))}',
                    onSelected: vm.selectGenre,
                  ),
                ],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _hint(
                      context,
                      locales.genreTrendHint(locales.bucket(vm.genreBucket)),
                    ),
                    const SizedBox(height: WkdSpace.s3),
                    GenreTrendChart(
                      trend: vm.genreTrend,
                      selected: genre,
                      dateFormat: locales.bucketFormat(vm.genreBucket),
                    ),
                  ],
                ),
              ),
              1.0,
            ),
          (discovered, vm.discovered.isEmpty ? 0.3 : 1.0),
        ]),
      ],
      if (vm.clients case var clients?) ...[
        _heading(
          context,
          locales.statisticsClients,
          hint: ClientStatisticsView.countedSince(locales, clients),
        ),
        _grid(
          width,
          _kpiWidth,
          WkdSpace.s4,
          ClientStatisticsView.kpis(locales, clients, chart),
        ),
        gap,
        grid([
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
        ]),
      ],
      if (vm.livestreams.isNotEmpty) ...[
        _heading(context, locales.statisticsLivestreams),
        StatisticsSection(child: _livestreams(context, vm)),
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
    var points = vm.timelinePoints;
    return [
      if (online != null)
        KpiTile(
          icon: Symbols.wifi_tethering,
          label: l.kpiOnlineNow,
          description: l.kpiOnlineNowInfo,
          value: '≥ ${l.number(online.length)}',
          note: l.kpiListeningNow(online.values.where((l) => l).length),
        ),
      KpiTile(
        icon: Symbols.play_circle,
        label: l.kpiPlays,
        description: l.kpiPlaysInfo,
        value: l.change(current.plays, previous.plays) ?? '–',
        note: l.comparedToPrevious('').trim(),
        trend: [for (var p in points) p.plays.toDouble()],
      ),
      KpiTile(
        icon: Symbols.schedule,
        label: l.kpiListeningTime,
        description: l.kpiListeningTimeInfo,
        value:
            l.change(current.listenedSeconds, previous.listenedSeconds) ?? '–',
        note: l.comparedToPrevious('').trim(),
        trend: [for (var p in points) p.listenedSeconds.toDouble()],
      ),
      KpiTile(
        icon: Symbols.timer,
        label: l.kpiAveragePlay,
        description: l.kpiAveragePlayInfo,
        value: l.duration(current.averageSeconds),
        note: change(current.averageSeconds, previous.averageSeconds),
      ),
      KpiTile(
        icon: Symbols.group,
        label: l.kpiListeners,
        description: l.kpiListenersInfo,
        value: l.listeners(current.averageActiveListeners),
        trend: [for (var p in points) p.activeListeners],
        note: change(
          current.averageActiveListeners,
          previous.averageActiveListeners,
        ),
      ),
      KpiTile(
        icon: Symbols.library_music,
        label: l.kpiCoverage,
        description: l.kpiDistinctRecordsInfo,
        value: l.percent(current.coverage),
        note: change(current.coverage, previous.coverage),
        share: current.coverage,
      ),
      KpiTile(
        icon: Symbols.leaderboard,
        label: l.kpiTopTenShare,
        description: l.kpiTopTenShareInfo,
        value: l.percent(current.topTenShare),
        share: current.topTenShare,
        note:
            change(current.topTenShare, previous.topTenShare) ??
            l.kpiTopTenShareNote,
      ),
      KpiTile(
        icon: Symbols.new_releases,
        label: l.discoveredTitle,
        description: l.kpiDiscoveredInfo,
        value: current.discoveredShare == null
            ? '–'
            : l.percent(current.discoveredShare!),
        share: current.discoveredShare,
        note: current.discoveredShare == null ? null : l.kpiDiscoveredNote,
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
}

/// Width of the dropdown menus of the sections (15rem).
const double _dropdownWidth = WkdSpace.s4 * 15;

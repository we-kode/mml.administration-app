import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/common/progress_indicator.dart';
import 'package:mml_admin/extensions/common/file_name.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/lib_color_schemes.g.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/models/clients/client_status.dart';
import 'package:mml_admin/models/clients/client_tag_filter.dart';
import 'package:mml_admin/models/common/model_base.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/statistics/client_statistics.dart';
import 'package:mml_admin/models/statistics/statistics_genre_series.dart';
import 'package:mml_admin/models/statistics/statistics_genre_trend.dart';
import 'package:mml_admin/models/statistics/statistics_heatmap_cell.dart';
import 'package:mml_admin/models/statistics/statistics_livestream_usage.dart';
import 'package:mml_admin/models/statistics/statistics_period.dart';
import 'package:mml_admin/models/statistics/statistics_report.dart';
import 'package:mml_admin/models/statistics/statistics_summary.dart';
import 'package:mml_admin/models/statistics/statistics_timeline_point.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';
import 'package:mml_admin/models/statistics/statistics_trends.dart';
import 'package:mml_admin/services/clients/client_status.dart';
import 'package:mml_admin/services/clients/clients.dart';
import 'package:mml_admin/services/common/messenger.dart';
import 'package:mml_admin/services/roles/permission.dart';
import 'package:mml_admin/types/roles/permissions.dart';
import 'package:mml_admin/services/statistics/statistics.dart';
import 'package:mml_admin/services/statistics/statistics_export.dart';
import 'package:mml_admin/types/statistics/genre_bucket.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';
import 'package:mml_admin/types/statistics/statistics_metric.dart';
import 'package:mml_admin/types/statistics/statistics_range.dart';
import 'package:mml_admin/view_models/common/disposable_notifier.dart';

/// View model of the statistics screen.
class StatisticsViewModel extends ChangeNotifier with DisposableNotifier {
  /// Route of the statistics screen.
  static String route = '/statistics';

  final PermissionService _permissions = PermissionService.getInstance();

  /// Whether the statistics can be exported.
  bool get canExport => _permissions.can([Permissions.statisticsExport]);

  /// Number of unplayed records loaded at once.
  static const int unplayedChunk = 20;

  /// Metrics of the timeline and of the heatmap.
  static const List<StatisticsMetric> courseMetrics = [
    StatisticsMetric.plays,
    StatisticsMetric.time,
    StatisticsMetric.listeners,
    StatisticsMetric.livestreamListeners,
  ];

  /// Fewest plays of an entry ranked by the skip rate, the same as
  /// `StatisticsLimits.MinRatePlays` of Media.
  static const int minRatePlays = 5;

  /// Longest period in days, whose genre course is split into weeks, the same
  /// as `StatisticsLimits.WeeklyGenreDays` of Media.
  static const int weeklyGenreDays = 92;

  final StatisticsService _service;
  final ClientStatusService _statuses;
  final Future<ModelList> Function() _loadOnlineClients;
  final DateTime Function() _now;
  StreamSubscription<(String, ClientStatus)>? _statusChanges;

  /// Locales of the app.
  late AppLocalizations locales;

  /// Selected range of the period.
  StatisticsRange range = StatisticsRange.month;

  /// The evaluated period.
  late StatisticsPeriod period;

  /// Whether data is loading.
  bool loading = false;

  /// Key figures of the period and of the period before.
  StatisticsSummary? summary;

  /// Counters per day or per year.
  List<StatisticsTimelinePoint> timeline = [];

  /// Metric shown in the timeline.
  StatisticsMetric timelineMetric = StatisticsMetric.plays;

  /// Dimension of the shown top list.
  StatisticsDimension dimension = StatisticsDimension.record;

  /// Metric the top list is ranked by.
  StatisticsMetric topMetric = StatisticsMetric.plays;

  /// Entries of the shown top list.
  List<StatisticsTopItem> top = [];

  /// Dimension of the shown trends.
  StatisticsDimension trendDimension = StatisticsDimension.record;

  /// Entries of the [trendDimension] whose plays changed most.
  StatisticsTrends trends = StatisticsTrends();

  /// Records played for the first time in the period.
  List<StatisticsTopItem> discovered = [];

  /// Plays of the most played genres per week, month or year.
  StatisticsGenreTrend genreTrend = StatisticsGenreTrend();

  String? _genreId;

  /// Genre highlighted in the genre course, the most played one by default.
  StatisticsGenreSeries? get genre =>
      genreTrend.genres.where((g) => g.id == _genreId).firstOrNull ??
      genreTrend.genres.firstOrNull;

  /// Highlights the [genre] in the genre course.
  void selectGenre(StatisticsGenreSeries genre) {
    _genreId = genre.id;
    notifyListeners();
  }

  /// Layout of the heatmap.
  HeatmapLayout layout = HeatmapLayout.weekdayHour;

  /// Metric the heatmap is colored by.
  StatisticsMetric heatmapMetric = StatisticsMetric.listeners;

  /// Cells of the heatmap.
  List<StatisticsHeatmapCell> heatmap = [];

  /// Numbers of the registered clients in the period or null, if the server
  /// does not count them.
  ClientStatistics? clients;

  /// Usage of the livestreams in the period.
  List<StatisticsLivestreamUsage> livestreams = [];

  /// Ids of the clients, which are online now, and whether they are listening,
  /// or null if the server does not know the online status. Kept up to date
  /// with the changes sent by the server.
  Map<String, bool>? onlineClients;

  /// Loaded records, which were not played in the period.
  final List<ModelBase> unplayed = [];

  /// Number of records, which were not played in the period.
  int unplayedCount = 0;

  int _session = 0;

  /// Initializes the view model with the [service], the function loading the
  /// online clients and the clock used.
  StatisticsViewModel({
    StatisticsService? service,
    ClientStatusService? statuses,
    Future<ModelList> Function()? loadOnlineClients,
    DateTime Function()? now,
  }) : _service = service ?? StatisticsService.getInstance(),
       _statuses = statuses ?? ClientStatusService.getInstance(),
       _loadOnlineClients =
           loadOnlineClients ??
           (() => ClientService.getInstance().getClients(
             null,
             0,
             500,
             ClientTagFilter(online: true),
           )),
       _now = now ?? DateTime.now {
    period = StatisticsPeriod.lastDays(range.days!, _now());
    _statusChanges = _statuses.changes.listen(_onStatusChanged);
  }

  @override
  void dispose() {
    _statusChanges?.cancel();
    super.dispose();
  }

  void _onStatusChanged((String, ClientStatus) change) {
    var online = onlineClients;
    if (online == null) {
      return;
    }

    var (clientId, status) = change;
    if (status.isOnline) {
      online[clientId] = status.isListening;
    } else {
      online.remove(clientId);
    }
    notifyListeners();
  }

  /// Initializes the view model and loads the statistics. Can be called while
  /// widgets are built, the listeners are notified afterwards.
  Future<bool> init(BuildContext context) {
    locales = AppLocalizations.of(context)!;
    return Future.microtask(() async {
      await load();
      return true;
    });
  }

  /// Counters of all days or, in yearly periods, of all years of the period.
  /// Days or years without plays are zero.
  List<StatisticsTimelinePoint> get timelinePoints {
    int key(DateTime date) => date.year * 10000 + date.month * 100 + date.day;
    var byDate = {for (var p in timeline) key(p.date): p};
    var dates = period.yearly
        ? [for (var y = period.from.year; y <= period.to.year; y++) DateTime(y)]
        : [
            for (
              var day = period.from;
              !day.isAfter(period.to);
              day = DateTime(day.year, day.month, day.day + 1)
            )
              day,
          ];
    return [
      for (var date in dates)
        byDate[key(date)] ?? StatisticsTimelinePoint(date: date),
    ];
  }

  /// Steps the genre course of the period is split into.
  GenreBucket get genreBucket {
    if (period.yearly) {
      return GenreBucket.year;
    }

    var days = DateTime.utc(period.to.year, period.to.month, period.to.day)
        .difference(
          DateTime.utc(period.from.year, period.from.month, period.from.day),
        )
        .inDays;
    return days < weeklyGenreDays ? GenreBucket.week : GenreBucket.month;
  }

  /// Whether nothing was played or streamed in the period.
  bool get isEmpty {
    var current = summary?.current;
    return current == null ||
        current.plays == 0 &&
            current.livestreamSeconds == 0 &&
            current.averageActiveListeners == 0;
  }

  /// Selects a [range], which is not [StatisticsRange.custom], and loads it.
  Future<void> selectRange(StatisticsRange range) async {
    var today = _now();
    this.range = range;
    period = range == StatisticsRange.years
        ? StatisticsPeriod.lastYears(_service.status.value?.years ?? 5, today)
        : StatisticsPeriod.lastDays(range.days!, today);
    await load();
  }

  /// Selects the days from [start] to [end] and loads them.
  Future<void> selectDays(DateTime start, DateTime end) async {
    range = StatisticsRange.custom;
    period = StatisticsPeriod(start, end);
    await load();
  }

  /// Shows the [metric] in the timeline.
  void selectTimelineMetric(StatisticsMetric metric) {
    timelineMetric = metric;
    notifyListeners();
  }

  /// Metrics the top lists can be ranked by.
  static const topMetrics = [
    StatisticsMetric.plays,
    StatisticsMetric.time,
    StatisticsMetric.skipRate,
  ];

  /// Shows the top list of the [dimension] ranked by the [metric].
  Future<void> selectTop(
    StatisticsDimension dimension,
    StatisticsMetric metric,
  ) async {
    this.dimension = dimension;
    topMetric = metric;
    var session = _session;
    var items = await _service.top(period, dimension, metric);
    if (session == _session) {
      top = items;
      notifyListeners();
    }
  }

  /// Shows the trends of the [dimension].
  Future<void> selectTrends(StatisticsDimension dimension) async {
    trendDimension = dimension;
    var session = _session;
    var result = await _service.trends(period, dimension);
    if (session == _session) {
      trends = result;
      notifyListeners();
    }
  }

  /// Shows the heatmap with the [layout] colored by the [metric].
  Future<void> selectHeatmap(
    HeatmapLayout layout,
    StatisticsMetric metric,
  ) async {
    var reload = layout != this.layout;
    this.layout = layout;
    heatmapMetric = metric;
    if (!reload) {
      notifyListeners();
      return;
    }

    var session = _session;
    var cells = await _service.heatmap(period, layout);
    if (session == _session) {
      heatmap = cells;
      notifyListeners();
    }
  }

  /// Loads all statistics of the [period].
  Future<void> load() async {
    var session = ++_session;
    loading = true;
    notifyListeners();
    try {
      var results = await Future.wait([
        _service.summary(period),
        _service.timeline(period),
        _service.top(period, dimension, topMetric),
        _service.heatmap(period, layout),
        _service.unplayed(period, 0, unplayedChunk),
        _loadOnlineClients(),
        _service.trends(period, trendDimension),
        _service.discovered(period),
        _service.genres(period),
        _service.livestreams(period),
        if (_permissions.can([Permissions.clientsStatistics]))
          _service
              .clients(period)
              .then<ClientStatistics?>((c) => c, onError: (_) => null)
        else
          Future<ClientStatistics?>.value(),
      ]);
      if (session != _session) {
        return;
      }

      summary = results[0] as StatisticsSummary;
      timeline = results[1] as List<StatisticsTimelinePoint>;
      top = results[2] as List<StatisticsTopItem>;
      heatmap = results[3] as List<StatisticsHeatmapCell>;
      var unplayedList = results[4] as ModelList;
      unplayed
        ..clear()
        ..addAll(unplayedList.whereType<ModelBase>());
      unplayedCount = unplayedList.totalCount;
      trends = results[6] as StatisticsTrends;
      discovered = results[7] as List<StatisticsTopItem>;
      genreTrend = results[8] as StatisticsGenreTrend;
      livestreams = results[9] as List<StatisticsLivestreamUsage>;
      clients = results[10] as ClientStatistics?;
      var online = (results[5] as ModelList).whereType<Client>().toList();
      var supported = online.isEmpty || online.any((c) => c.status != null);
      onlineClients = supported
          ? {
              for (var client in online)
                if (client.status?.isOnline == true)
                  client.clientId!: client.isListening == true,
            }
          : null;
      for (var client in online) {
        if (client.status case var status?) {
          _statuses.update(client.clientId!, status);
        }
      }
    } catch (_) {
      // Errors are shown by the api service.
    } finally {
      if (session == _session) {
        loading = false;
        notifyListeners();
      }
    }
  }

  /// Loads the next unplayed records.
  Future<void> loadMoreUnplayed() async {
    var session = _session;
    var more = await _service.unplayed(period, unplayed.length, unplayedChunk);
    if (session == _session) {
      unplayed.addAll(more.whereType<ModelBase>());
      notifyListeners();
    }
  }

  /// Loads the top lists of all dimensions and returns the report of the
  /// [period].
  Future<StatisticsReport> report() async {
    var tops = <StatisticsDimension, List<StatisticsTopItem>>{};
    await Future.wait([
      for (var dimension in StatisticsDimension.values)
        _service
            .top(period, dimension, StatisticsMetric.plays)
            .then((items) => tops[dimension] = items),
    ]);
    return StatisticsReport(
      period: period,
      summary: summary!,
      timeline: timeline,
      tops: {
        for (var dimension in StatisticsDimension.values)
          dimension: tops[dimension]!,
      },
      layout: layout,
      heatmap: heatmap,
      trendDimension: trendDimension,
      trends: trends,
      discovered: discovered,
      genres: genreTrend,
      livestreams: livestreams,
      sharingShare: clients?.sharingShare,
    );
  }

  /// Saves the report as PDF, if [pdf] is set, or as CSV to a file chosen by
  /// the admin.
  Future<void> export({required bool pdf}) async {
    var messenger = MessengerService.getInstance();
    Uint8List? bytes;
    StatisticsReport? report;
    try {
      (report, bytes) = await withProgress(() async {
        var report = await this.report();
        return (
          report,
          pdf
              ? await StatisticsExport.pdfInBackground(
                  locales,
                  report,
                  lightColorScheme,
                )
              : StatisticsExport(locales).csv(report),
        );
      });
    } on DioException {
      // Errors of the requests are shown by the api service.
    } catch (e) {
      messenger.showMessage(messenger.unexpectedError(e.toString()));
    }

    if (bytes == null || report == null) {
      return;
    }

    var name =
        '${locales.statistics}_${report.period.label(locales.localeName)}'
            .toFileName();
    var location = await getSaveLocation(
      suggestedName: '$name.${pdf ? 'pdf' : 'csv'}',
    );
    if (location == null) {
      return;
    }

    await XFile.fromData(bytes).saveTo(location.path);
    messenger.showMessage(locales.exportSaved);
  }
}

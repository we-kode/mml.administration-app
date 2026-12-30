import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/statistics/statistics_kpis.dart';
import 'package:mml_admin/models/statistics/statistics_livestream_usage.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';

/// Texts of the rows, which the CSV and PDF reports share. Values, which only
/// devices sharing their statistics report, are shares.
class StatisticsRows {
  final AppLocalizations _locales;

  /// Initializes the rows with the language of the report.
  const StatisticsRows(this._locales);

  /// Name of the [item] and its shares of the plays and of the listening time
  /// of the period.
  List<String> topRow(StatisticsTopItem item, StatisticsKpis total) => [
    name(item),
    _locales.shareOf(item.plays, total.plays),
    _locales.shareOf(item.listenedSeconds, total.listenedSeconds),
  ];

  /// Titles of the columns of [livestreamRow].
  List<String> livestreamHeader() => [
    _locales.displayName,
    _locales.livestreamPeak,
    _locales.livestreamAverageListeners,
    _locales.livestreamClientsPerDay,
    _locales.livestreamTimePerClient,
    _locales.livestreamHlsShare,
    _locales.livestreamAvailability,
  ];

  /// Usage of a livestream.
  List<String> livestreamRow(StatisticsLivestreamUsage usage) => [
    usage.name ?? _locales.livestreamDeleted,
    _locales.number(usage.peakListeners),
    _locales.number(usage.averageListeners, decimals: 1),
    _locales.number(usage.averageClientsPerDay, decimals: 1),
    _locales.duration(usage.averageMinutesPerClient * 60),
    _locales.percent(usage.fallbackShare),
    _locales.percent(usage.availability),
  ];

  /// Name of the [item] with its details.
  String name(StatisticsTopItem item) => [
    _locales.itemName(item),
    if (item.detail != null) item.detail!,
  ].join(' · ');

  /// Names, values and changes of the key figures.
  List<(String, String, String)> kpis(
    StatisticsKpis current,
    StatisticsKpis previous,
  ) {
    var l = _locales;
    String change(num now, num before) => l.change(now, before) ?? '–';
    return [
      (l.kpiPlays, '–', change(current.plays, previous.plays)),
      (
        l.kpiListeningTime,
        '–',
        change(current.listenedSeconds, previous.listenedSeconds),
      ),
      (
        l.kpiAveragePlay,
        l.duration(current.averageSeconds),
        change(current.averageSeconds, previous.averageSeconds),
      ),
      (
        l.kpiCompleted,
        l.percent(current.completionRate),
        change(current.completionRate, previous.completionRate),
      ),
      (
        l.kpiSkipped,
        l.percent(current.skipRate),
        change(current.skipRate, previous.skipRate),
      ),
      (
        l.kpiListeners,
        l.listeners(current.averageActiveListeners),
        change(current.averageActiveListeners, previous.averageActiveListeners),
      ),
      (
        l.kpiTopTenShare,
        l.percent(current.topTenShare),
        change(current.topTenShare, previous.topTenShare),
      ),
      (
        l.discoveredTitle,
        current.discoveredShare == null
            ? '–'
            : l.percent(current.discoveredShare!),
        current.discoveredShare == null || previous.discoveredShare == null
            ? '–'
            : change(current.discoveredShare!, previous.discoveredShare!),
      ),
      (
        l.kpiCoverage,
        l.percent(current.coverage),
        change(current.coverage, previous.coverage),
      ),
      (
        l.kpiLivestreamTime,
        l.duration(current.livestreamSeconds),
        change(current.livestreamSeconds, previous.livestreamSeconds),
      ),
    ];
  }
}

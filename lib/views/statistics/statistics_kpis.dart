import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/components/statistics/kpi_tile.dart';
import 'package:mml_admin/extensions/statistics/statistics_labels.dart';
import 'package:mml_admin/models/statistics/statistics_kpis.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';

/// Returns the tiles with the key figures of the [current] period, which are
/// compared with those of the [previous] one.
List<Widget> statisticsKpis(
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
      value: l.change(current.listenedSeconds, previous.listenedSeconds) ?? '–',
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

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/models/statistics/client_statistics.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/models/records/record_language.dart';
import 'package:mml_admin/models/statistics/statistics_genre_trend.dart';
import 'package:mml_admin/models/statistics/statistics_heatmap_cell.dart';
import 'package:mml_admin/models/statistics/statistics_livestream_usage.dart';
import 'package:mml_admin/models/statistics/statistics_period.dart';
import 'package:mml_admin/models/statistics/statistics_status.dart';
import 'package:mml_admin/models/statistics/statistics_summary.dart';
import 'package:mml_admin/models/statistics/statistics_timeline_point.dart';
import 'package:mml_admin/models/statistics/statistics_top_item.dart';
import 'package:mml_admin/models/statistics/statistics_trends.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';
import 'package:mml_admin/types/statistics/statistics_metric.dart';
import 'package:mml_admin/extensions/common/dio_exception.dart';

/// Service that loads the anonymous listening statistics of the server and
/// changes their settings.
class StatisticsService {
  /// Key of the server setting which enables the statistics.
  static const String enabledSettingKey = 'StatisticsEnabled';

  /// Key of the server setting which stores the retention of the daily
  /// counters in days.
  static const String retentionDaysSettingKey = 'StatisticsRetentionDays';

  /// Key of the server setting which stores the retention of the yearly
  /// counters in years.
  static const String yearsSettingKey = 'StatisticsYears';

  /// Instance of the statistics service.
  static final StatisticsService _instance = StatisticsService._(
    ApiService.getInstance().request,
  );

  final Future<Response<dynamic>> Function(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  })
  _request;

  /// Last loaded state of the statistics, null as long as it is not loaded or
  /// if the server does not support statistics.
  final ValueNotifier<StatisticsStatus?> status = ValueNotifier(null);

  StatisticsService._(this._request);

  /// Creates a service, which sends its requests with [request].
  @visibleForTesting
  StatisticsService.test(this._request);

  /// Returns the singleton instance of the [StatisticsService].
  static StatisticsService getInstance() {
    return _instance;
  }

  /// Loads the state of the statistics. Servers without statistics answer
  /// with 404, then the state is null.
  Future<void> refresh() async {
    try {
      var response = await _request(
        '/media/statistics/status',
        options: Options(method: 'GET'),
      );
      status.value = StatisticsStatus.fromJson(response.data);
    } on DioException catch (e) {
      if (e.isNotFound) {
        status.value = null;
      }
    } catch (_) {
      // Other errors are shown by the api service, the last state is kept.
    }
  }

  /// Saves the server setting [key] with [value] and reloads the state.
  Future<void> saveSetting(String key, Object value) async {
    await _request(
      '/media/settings/$key',
      data: {'value': value.toString()},
      options: Options(method: 'POST', contentType: Headers.jsonContentType),
    );
    await refresh();
  }

  /// Loads the key figures of the [period] and of the period before.
  Future<StatisticsSummary> summary(StatisticsPeriod period) async {
    return StatisticsSummary.fromJson(await _get('summary', period));
  }

  /// Loads the [take] entries of the [dimension] with the most plays, listened
  /// time or the highest share of skipped plays, depending on the [metric].
  Future<List<StatisticsTopItem>> top(
    StatisticsPeriod period,
    StatisticsDimension dimension,
    StatisticsMetric metric, {
    int take = 10,
  }) async {
    var data = await _get('top', period, {
      'dimension': dimension.name,
      'metric': metric.name,
      'take': take.toString(),
    });
    return [
      for (var item in data)
        StatisticsTopItem.fromJson(_withLanguageNames(item, dimension)),
    ];
  }

  /// Returns the [item] with the names of its languages in the language of the
  /// app, if the [dimension] groups by language.
  static Map<String, dynamic> _withLanguageNames(
    Map<String, dynamic> item,
    StatisticsDimension dimension,
  ) => dimension != StatisticsDimension.language || item['name'] == null
      ? item
      : {
          ...item,
          'name': RecordLanguage.namesOf(
            item['name'],
            AppearanceService.getInstance().resolvedLocale.languageCode,
          ),
        };

  /// Loads the [take] entries of the [dimension], whose plays increased or
  /// decreased most compared to the period before.
  Future<StatisticsTrends> trends(
    StatisticsPeriod period,
    StatisticsDimension dimension, {
    int take = 5,
  }) async {
    Map<String, dynamic> data = await _get('trends', period, {
      'dimension': dimension.name,
      'take': take.toString(),
    });
    return StatisticsTrends.fromJson({
      for (var MapEntry(:key, :value) in data.entries)
        key: value is List
            ? [for (var item in value) _withLanguageNames(item, dimension)]
            : value,
    });
  }

  /// Loads the [take] records played for the first time in the [period].
  Future<List<StatisticsTopItem>> discovered(
    StatisticsPeriod period, {
    int take = 10,
  }) async {
    var data = await _get('discovered', period, {'take': take.toString()});
    return [for (var item in data) StatisticsTopItem.fromJson(item)];
  }

  /// Loads the plays of the [take] most played genres per week, month or year.
  Future<StatisticsGenreTrend> genres(
    StatisticsPeriod period, {
    int take = 5,
  }) async {
    return StatisticsGenreTrend.fromJson(
      await _get('genres', period, {'take': take.toString()}),
    );
  }

  /// Loads the cells of the heatmap with the [layout]. Hours are shown in the
  /// local time zone.
  Future<List<StatisticsHeatmapCell>> heatmap(
    StatisticsPeriod period,
    HeatmapLayout layout,
  ) async {
    var data = await _get('heatmap', period, {
      'layout': layout.name,
      'utcOffset': DateTime.now().timeZoneOffset.inMinutes.toString(),
    });
    return [for (var cell in data) StatisticsHeatmapCell.fromJson(cell)];
  }

  /// Loads the counters per day or, in yearly periods, per year.
  Future<List<StatisticsTimelinePoint>> timeline(
    StatisticsPeriod period,
  ) async {
    var data = await _get('timeline', period);
    return [for (var point in data) StatisticsTimelinePoint.fromJson(point)];
  }

  /// Loads the usage of the livestreams in the [period]. Servers before 4.1.0
  /// return no livestreams.
  Future<List<StatisticsLivestreamUsage>> livestreams(
    StatisticsPeriod period,
  ) async {
    try {
      var data = await _get('livestreams', period);
      return [for (var item in data) StatisticsLivestreamUsage.fromJson(item)];
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return [];
      }

      rethrow;
    }
  }

  /// Loads [take] records starting at [offset], which were not played in the
  /// [period].
  Future<ModelList> unplayed(
    StatisticsPeriod period,
    int offset,
    int take,
  ) async {
    var data = await _get('unplayed', period, {
      'skip': offset.toString(),
      'take': take.toString(),
    });
    return ApiService.toModelList(data, Record.fromJson, offset: offset);
  }

  /// Loads the numbers of the registered clients of the [period]. Returns
  /// null, if the server does not count them.
  Future<ClientStatistics?> clients(StatisticsPeriod period) async {
    var query = period.toQuery()..remove('yearly');
    try {
      var response = await _request(
        '/identity/client/statistics',
        queryParameters: query,
        options: Options(method: 'GET'),
      );
      return ClientStatistics.fromJson(response.data);
    } on DioException catch (e) {
      if (e.isNotFound) {
        return null;
      }
      rethrow;
    }
  }

  Future<dynamic> _get(
    String path,
    StatisticsPeriod period, [
    Map<String, String> parameters = const {},
  ]) async {
    var response = await _request(
      '/media/statistics/$path',
      queryParameters: {...period.toQuery(), ...parameters},
      options: Options(method: 'GET'),
    );
    return response.data;
  }
}

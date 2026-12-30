import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_admin/models/records/record.dart';
import 'package:mml_admin/models/statistics/statistics_period.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/services/statistics/statistics.dart';
import 'package:mml_admin/types/settings/app_language.dart';
import 'package:mml_admin/types/statistics/heatmap_layout.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';
import 'package:mml_admin/types/statistics/statistics_metric.dart';

void main() {
  late List<(String, Map<String, dynamic>?, dynamic)> requests;
  late dynamic answer;
  late StatisticsService service;
  final period = StatisticsPeriod(
    DateTime(2026, 11, 1),
    DateTime(2026, 11, 30),
  );

  setUp(() {
    requests = [];
    answer = null;
    service = StatisticsService.test((
      path, {
      data,
      queryParameters,
      options,
    }) async {
      requests.add((path, queryParameters, data));
      if (answer is DioException) throw answer as DioException;
      return Response(
        requestOptions: RequestOptions(path: path),
        data: answer,
      );
    });
  });

  test('a server without statistics has no status', () async {
    var options = RequestOptions();
    answer = DioException(
      requestOptions: options,
      response: Response(requestOptions: options, statusCode: 404),
    );

    await service.refresh();

    expect(service.status.value, isNull);
  });

  test('loads the status and saves settings', () async {
    answer = {'enabled': true, 'retentionDays': 400, 'years': 5};
    await service.saveSetting(StatisticsService.enabledSettingKey, false);

    expect(requests.first.$1, '/media/settings/StatisticsEnabled');
    expect(requests.first.$3, {'value': 'false'});
    expect(requests.last.$1, '/media/statistics/status');
    expect(service.status.value!.years, 5);
  });

  test('shows the names of languages in the language of the app', () async {
    var appearance = AppearanceService.getInstance();
    appearance.language = AppLanguage.parse('en');
    addTearDown(() => appearance.language = AppLanguage.system);
    var item = {'name': 'Deutsch/Russisch', 'plays': 3};
    answer = [
      item,
      {'plays': 1},
    ];

    var top = await service.top(
      period,
      StatisticsDimension.language,
      StatisticsMetric.plays,
    );
    var genres = await service.top(
      period,
      StatisticsDimension.genre,
      StatisticsMetric.plays,
    );
    answer = {
      'rising': [item],
      'falling': [],
    };
    var trends = await service.trends(period, StatisticsDimension.language);

    expect(top.map((item) => item.name), ['German/Russian', null]);
    expect(genres.first.name, 'Deutsch/Russisch');
    expect(trends.rising.single.name, 'German/Russian');
  });

  test('sends the period, dimension and metric of a top list', () async {
    answer = [
      {'name': 'Rock', 'plays': 3, 'listenedSeconds': 60, 'variants': 2},
    ];

    var items = await service.top(
      period,
      StatisticsDimension.titleGroup,
      StatisticsMetric.time,
    );

    expect(items.single.name, 'Rock');
    expect(requests.single.$2, {
      'from': '2026-11-01',
      'to': '2026-11-30',
      'yearly': 'false',
      'dimension': 'titleGroup',
      'metric': 'time',
      'take': '10',
    });
  });

  test('sends the layout and offset of a heatmap', () async {
    answer = [
      {
        'row': 1,
        'column': 20,
        'plays': 2,
        'averageListeners': 1.5,
        'averageLivestreamListeners': 2.5,
      },
    ];

    var cells = await service.heatmap(period, HeatmapLayout.monthWeekday);

    expect(cells.single.averageListeners, 1.5);
    expect(cells.single.averageLivestreamListeners, 2.5);
    expect(requests.single.$2!['layout'], 'monthWeekday');
    expect(
      requests.single.$2!['utcOffset'],
      '${DateTime.now().timeZoneOffset.inMinutes}',
    );
  });

  test('loads the usage of the livestreams', () async {
    answer = [
      {
        'id': 'a',
        'name': 'Radio',
        'peakListeners': 3,
        'averageListeners': 1.5,
        'fallbackShare': 0.25,
        'averageClientsPerDay': 2,
        'averageMinutesPerClient': 90,
        'availability': 0.99,
        'points': [],
      },
    ];

    var usage = await service.livestreams(period);

    expect(requests.single.$1, '/media/statistics/livestreams');
    expect(usage.single.name, 'Radio');
    expect(usage.single.averageMinutesPerClient, 90);
    expect(usage.single.availability, 0.99);
  });

  test('servers without livestream statistics return none', () async {
    var options = RequestOptions();
    answer = DioException(
      requestOptions: options,
      response: Response(requestOptions: options, statusCode: 404),
    );

    expect(await service.livestreams(period), isEmpty);
  });

  test('loads unplayed records as list', () async {
    answer = {
      'totalCount': 7,
      'items': [
        {'recordId': 'r1', 'title': 'Title', 'date': '2026-01-01T00:00:00Z'},
      ],
    };

    var list = await service.unplayed(period, 0, 20);

    expect(list.totalCount, 7);
    expect((list[0] as Record).title, "Title");
  });

  test('loads the numbers of the registered clients', () async {
    answer = {
      'total': 5,
      'active': 3,
      'activeDays': 30,
      'countedSince': '2026-11-10',
      'days': [
        {
          'day': '2026-11-01',
          'total': 4,
          'registered': 2,
          'deletedByAdmin': 1,
          'deletedByClient': 0,
          'active': 2,
        },
      ],
    };

    var clients = (await service.clients(period))!;

    expect(requests.single.$1, '/identity/client/statistics');
    expect(requests.single.$2, {'from': '2026-11-01', 'to': '2026-11-30'});
    expect(clients.total, 5);
    expect(clients.countedSince, DateTime(2026, 11, 10));
    expect(clients.days.single.deleted, 1);
  });

  test('servers without client statistics return none', () async {
    var options = RequestOptions();
    answer = DioException(
      requestOptions: options,
      response: Response(requestOptions: options, statusCode: 404),
    );

    expect(await service.clients(period), isNull);
  });
}

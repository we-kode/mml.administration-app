import 'package:mml_admin/models/statistics/statistics_genre_trend.dart';
import 'package:mml_admin/models/statistics/statistics_genre_series.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/l10n/admin_app_localizations.dart';
import 'package:mml_admin/models/clients/client.dart';
import 'package:mml_admin/models/clients/client_status.dart';
import 'package:mml_admin/models/common/model_list.dart';
import 'package:mml_admin/models/statistics/statistics_period.dart';
import 'package:mml_admin/models/statistics/statistics_timeline_point.dart';
import 'package:mml_admin/services/clients/client_status.dart';
import 'package:mml_admin/services/statistics/statistics.dart';
import 'package:mml_admin/types/statistics/genre_bucket.dart';
import 'package:mml_admin/types/statistics/statistics_dimension.dart';
import 'package:mml_admin/types/statistics/statistics_range.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
import 'package:provider/provider.dart';

void main() {
  late List<Map<String, dynamic>?> queries;
  late StatisticsViewModel vm;

  dynamic answer(String path) => switch (path) {
    '/media/statistics/summary' => {
      'current': {'plays': 3},
      'previous': {'plays': 1},
    },
    '/media/statistics/unplayed' => {'totalCount': 0, 'items': []},
    '/media/statistics/trends' => {
      'rising': [
        {'id': 'r', 'name': 'New', 'plays': 4, 'previousPlays': 1},
      ],
      'falling': [],
    },
    '/media/statistics/discovered' => [
      {'id': 'd', 'name': 'Fresh', 'plays': 2},
    ],
    '/media/statistics/genres' => {
      'buckets': ['2026-11-02', '2026-11-09'],
      'totals': [4, 0],
      'genres': [
        {
          'id': 'g',
          'name': 'Rock',
          'plays': [1, 0],
        },
      ],
    },
    _ => [],
  };

  setUp(() {
    queries = [];
    var service = StatisticsService.test((
      path, {
      data,
      queryParameters,
      options,
    }) async {
      queries.add(queryParameters);
      return Response(
        requestOptions: RequestOptions(path: path),
        data: answer(path),
      );
    });
    vm = StatisticsViewModel(
      service: service,
      loadOnlineClients: () async => ModelList(
        [
          Client(clientId: 'a', isOnline: true, isListening: true),
          Client(clientId: 'b', isOnline: true, isListening: false),
        ],
        0,
        2,
      ),
      now: () => DateTime(2026, 12, 3),
    );
  });

  test('loads the last 30 days with the online clients', () async {
    await vm.load();

    expect(vm.summary!.current.plays, 3);
    expect(vm.isEmpty, isFalse);
    expect(vm.onlineClients, hasLength(2));
    expect(queries.first!['from'], '2026-11-04');
  });

  testWidgets('initializing while the screen is built notifies afterwards', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChangeNotifierProvider<StatisticsViewModel>(
          create: (_) => vm,
          builder: (context, _) {
            var model = Provider.of<StatisticsViewModel>(
              context,
              listen: false,
            );
            return FutureBuilder(
              future: model.init(context),
              builder: (context, _) => Consumer<StatisticsViewModel>(
                builder: (context, vm, _) =>
                    Text('${vm.summary?.current.plays}'),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('3'), findsOneWidget);
  });

  test('the online clients follow the changes of the server', () async {
    var statuses = ClientStatusService.test();
    vm = StatisticsViewModel(
      service: StatisticsService.test(
        (path, {data, queryParameters, options}) async => Response(
          requestOptions: RequestOptions(path: path),
          data: answer(path),
        ),
      ),
      statuses: statuses,
      loadOnlineClients: () async => ModelList(
        [Client(clientId: 'a', isOnline: true, isListening: false)],
        0,
        1,
      ),
    );
    await vm.load();

    statuses.update('b', const ClientStatus(isOnline: true, isListening: true));
    statuses.update(
      'a',
      const ClientStatus(isOnline: false, isListening: false),
    );
    await Future<void>.delayed(Duration.zero);

    expect(vm.onlineClients, {'b': true});
  });

  test('loads the trends, discovered records and genres', () async {
    await vm.load();

    expect(vm.trends.rising.single.previousPlays, 1);
    expect(vm.discovered.single.name, 'Fresh');
    var rock = vm.genreTrend.genres.single;
    expect(vm.genreTrend.share(rock, 0), 0.25);
    expect(vm.genreTrend.share(rock, 1), 0);
    expect(vm.genreTrend.totalShare(rock), 0.25);

    await vm.selectTrends(StatisticsDimension.genre);
    expect(vm.trendDimension, StatisticsDimension.genre);
    expect(queries.last!['dimension'], 'genre');
  });

  test('the genre course highlights the chosen or the most played genre', () {
    StatisticsGenreSeries series(String id) =>
        StatisticsGenreSeries(id: id, name: id);
    vm.genreTrend = StatisticsGenreTrend(genres: [series('a'), series('b')]);
    expect(vm.genre?.id, 'a');

    vm.selectGenre(vm.genreTrend.genres.last);
    expect(vm.genre?.id, 'b');

    // a new period without the chosen genre falls back to the most played
    vm.genreTrend = StatisticsGenreTrend(genres: [series('c')]);
    expect(vm.genre?.id, 'c');
    expect(StatisticsViewModel().genre, isNull);
  });

  test('the timeline adds days and years without plays', () {
    vm.period = StatisticsPeriod(DateTime(2026, 3, 28), DateTime(2026, 4, 2));
    vm.timeline = [
      StatisticsTimelinePoint(date: DateTime(2026, 3, 30), plays: 3),
    ];
    expect([for (var p in vm.timelinePoints) p.plays], [0, 0, 3, 0, 0, 0]);

    vm.period = StatisticsPeriod(
      DateTime(2024),
      DateTime(2026, 12, 31),
      yearly: true,
    );
    vm.timeline = [];
    expect([for (var p in vm.timelinePoints) p.date.year], [2024, 2025, 2026]);
  });

  test('the genre course is split by the length of the period', () {
    vm.period = StatisticsPeriod(DateTime(2026, 9, 1), DateTime(2026, 12, 1));
    expect(vm.genreBucket, GenreBucket.week);
    vm.period = StatisticsPeriod(DateTime(2026, 9, 1), DateTime(2026, 12, 2));
    expect(vm.genreBucket, GenreBucket.month);
    vm.period = StatisticsPeriod(
      DateTime(2024),
      DateTime(2026, 12, 31),
      yearly: true,
    );
    expect(vm.genreBucket, GenreBucket.year);
  });

  test('the years range evaluates whole years', () async {
    await vm.selectRange(StatisticsRange.years);

    expect(vm.period.yearly, isTrue);
    expect(queries.first!['from'], '2022-01-01');
  });

  test('a server without online status hides the online clients', () async {
    vm = StatisticsViewModel(
      service: StatisticsService.test(
        (path, {data, queryParameters, options}) async => Response(
          requestOptions: RequestOptions(path: path),
          data: answer(path),
        ),
      ),
      loadOnlineClients: () async => ModelList([Client(clientId: 'a')], 0, 1),
    );

    await vm.load();

    expect(vm.onlineClients, isNull);
  });
}

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/pvp/bloc/pvp_bloc.dart';
import 'package:guildwars2_companion/features/pvp/models/game.dart';
import 'package:guildwars2_companion/features/pvp/models/map.dart';
import 'package:guildwars2_companion/features/pvp/models/rank.dart';
import 'package:guildwars2_companion/features/pvp/models/season.dart';
import 'package:guildwars2_companion/features/pvp/models/standing.dart';
import 'package:guildwars2_companion/features/pvp/models/stats.dart';
import 'package:guildwars2_companion/features/pvp/pages/seasons.dart';
import 'package:guildwars2_companion/features/pvp/pages/games.dart';
import 'package:guildwars2_companion/features/pvp/pages/pvp.dart';
import 'package:guildwars2_companion/features/pvp/repositories/pvp.dart';
import 'package:guildwars2_companion/features/pvp/services/map.dart';
import 'package:guildwars2_companion/features/pvp/services/pvp.dart';
import 'package:guildwars2_companion/features/pvp/widgets/pvp_season_rank.dart';

final _standingJson = {
  'season_id': 'old',
  'current': {
    'total_points': 5,
    'division': 0,
    'tier': 1,
    'points': 2,
    'repeats': 0,
  },
  'best': {
    'total_points': 5,
    'division': 0,
    'tier': 1,
    'points': 2,
    'repeats': 0,
  },
};
final _seasonJson = {
  'id': 'old',
  'name': 'Old season',
  'start': '2015-01-01T00:00:00Z',
  'end': '2015-02-01T00:00:00Z',
  'active': false,
  'divisions': [],
};
final _gameJson = {
  'id': 'game',
  'map_id': 894,
  'started': '2024-01-01T00:00:00Z',
  'ended': '2024-01-01T00:10:00Z',
  'result': 'Victory',
  'team': 'Blue',
  'profession': 'Guardian',
  'rating_type': 'Unranked',
  'scores': {'red': 10, 'blue': 20},
};

class _PvpService extends PvpService {
  _PvpService({required super.dio});
  bool missingSeason = false;
  bool incompleteSeasons = false;
  int points = 1250;
  Object? failure;
  Object? rankFailure;
  Object? standingsFailure;
  Object? gamesFailure;
  List<PvpRank>? rankData;
  bool empty = false;
  int? rating;
  List<PvpSeasonRank>? seasonRanks;
  List<PvpStanding>? standings;
  int seasonCalls = 0;

  @override
  Future<PvpStats> getStats() async {
    if (failure != null) throw failure!;
    return PvpStats(pvpRank: 3, pvpRankPoints: points, pvpRankRollovers: 0);
  }

  @override
  Future<List<PvpRank>> getRanks() async {
    if (rankFailure != null) throw rankFailure!;
    return rankData ??
        [
          PvpRank(
            id: 1,
            finisherId: 1,
            name: 'Rabbit',
            icon: '',
            minRank: 1,
            maxRank: 9,
            levels: [PvpRankLevels(minRank: 1, maxRank: 9, points: 500)],
          ),
        ];
  }

  @override
  Future<List<PvpStanding>> getStandings() async {
    if (standingsFailure != null) throw standingsFailure!;
    return empty
        ? []
        : standings ??
              [PvpStanding.fromJson(_standingJson)..current.rating = rating];
  }

  @override
  Future<List<PvpGame>> getGames() async {
    if (gamesFailure != null) throw gamesFailure!;
    return empty ? [] : [PvpGame.fromJson(_gameJson)];
  }

  @override
  Future<PvpSeasonCatalog> getSeasons(List<String> ids) async {
    seasonCalls++;
    return PvpSeasonCatalog(
      incomplete: incompleteSeasons,
      seasons: missingSeason
          ? []
          : [PvpSeason.fromJson(_seasonJson)..ranks = seasonRanks],
    );
  }
}

class _MapService extends MapService {
  _MapService({required super.dio});
  bool missingMap = false;
  bool incomplete = false;
  Object? failure;
  Completer<void>? pending;
  int calls = 0;
  @override
  Future<PvpMapCatalog> getMaps(List<int> ids) async {
    calls++;
    await pending?.future;
    if (failure != null) throw failure!;
    return PvpMapCatalog(
      incomplete: incomplete,
      maps: missingMap
          ? []
          : [
              GameMap(
                id: 894,
                name: 'Spirit Watch',
                minLevel: 0,
                maxLevel: 0,
                defaultFloor: 26,
                type: 'Pvp',
                regionId: 6,
                regionName: 'PvP',
                continentId: 2,
                continentName: 'Mists',
              ),
            ],
    );
  }
}

List<PvpSeasonRank> _ranks({int offset = 0}) => [
  for (final (name, upper) in [
    ('Bronze', 899),
    ('Silver', 1199),
    ('Gold', 1499),
    ('Platinum', 1799),
    ('Legendary', 2099),
  ])
    PvpSeasonRank(
      name: name,
      description: '',
      icon: '',
      overlay: '',
      overlaySmall: '',
      tiers: [
        for (final delta in [-200, -100, 0])
          PvpRankTier(rating: upper + offset + delta),
      ],
    ),
];

void main() {
  DioException unavailable() => DioException(
    requestOptions: RequestOptions(path: '/pvp'),
    type: DioExceptionType.connectionError,
  );

  test(
    'PvP account sections fail independently without inventing empty data',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _PvpService(dio: dio);
      final maps = _MapService(dio: dio);
      final repository = PvpRepository(mapService: maps, pvpService: service);

      service.failure = unavailable();
      var data = await repository.getPvpData();
      expect(data.pvpStats, isNull);
      expect(data.pvpStandings!.single.current.totalPoints, 5);
      expect(data.pvpGames!.single.result, 'Victory');

      service
        ..failure = null
        ..standingsFailure = unavailable();
      final previousSeasonCalls = service.seasonCalls;
      data = await repository.getPvpData();
      expect(data.pvpStats!.pvpRank, 3);
      expect(data.pvpStandings, isNull);
      expect(data.pvpGames!.single.map!.name, 'Spirit Watch');
      expect(service.seasonCalls, previousSeasonCalls);

      service
        ..standingsFailure = null
        ..gamesFailure = unavailable();
      final previousMapCalls = maps.calls;
      data = await repository.getPvpData();
      expect(data.pvpGames, isNull);
      expect(data.pvpStandings!.single.season!.name, 'Old season');
      expect(maps.calls, previousMapCalls);

      service
        ..gamesFailure = null
        ..empty = true;
      data = await repository.getPvpData();
      expect(data.pvpStandings, isEmpty);
      expect(data.pvpGames, isEmpty);

      service.failure = DioException(
        requestOptions: RequestOptions(path: '/pvp/stats'),
        type: DioExceptionType.cancel,
      );
      await expectLater(repository.getPvpData(), throwsA(isA<DioException>()));
    },
  );

  test(
    'rank metadata failures preserve account statistics and recover',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _PvpService(dio: dio)..rankFailure = unavailable();
      final repository = PvpRepository(
        mapService: _MapService(dio: dio),
        pvpService: service,
      );
      var data = await repository.getPvpData();
      expect(data.rankMetadataIncomplete, isTrue);
      expect(data.pvpStats!.pvpRank, 3);
      expect(data.pvpStats!.pvpRankProgressPoints, isNull);
      expect(data.pvpGames!.single.result, 'Victory');
      service
        ..rankFailure = null
        ..rankData = [];
      expect((await repository.getPvpData()).rankMetadataIncomplete, isTrue);
      service.rankData = [
        PvpRank(
          id: 1,
          finisherId: 1,
          name: 'Rabbit',
          icon: '',
          minRank: 1,
          maxRank: 9,
          levels: [
            PvpRankLevels(minRank: 1, maxRank: 3, points: 500),
            PvpRankLevels(minRank: 3, maxRank: 9, points: 500),
          ],
        ),
      ];
      expect((await repository.getPvpData()).rankMetadataIncomplete, isTrue);
      service.rankData = null;
      data = await repository.getPvpData();
      expect(data.rankMetadataIncomplete, isFalse);
      expect(data.pvpStats!.pvpRankProgressPoints, 250);
    },
  );

  test(
    'partial and malformed account and rank responses are unavailable',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      var status = 200;
      Object body = {};
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(requestOptions: options, statusCode: status, data: body),
            );
          },
        ),
      );
      final service = PvpService(dio: dio);
      final repository = PvpRepository(
        mapService: _MapService(dio: dio),
        pvpService: service,
      );
      var data = await repository.getPvpData();
      expect(data.pvpStats, isNull);
      expect(data.pvpStandings, isNull);
      expect(data.pvpGames, isNull);
      status = 206;
      body = [];
      data = await repository.getPvpData();
      expect(data.pvpStats, isNull);
      expect(data.pvpStandings, isNull);
      expect(data.pvpGames, isNull);

      status = 200;
      body = [
        {..._gameJson, 'started': 'not a date'},
      ];
      await expectLater(service.getGames(), throwsFormatException);
    },
  );

  testWidgets(
    'open season detail shows account error instead of stale data and retries',
    (tester) async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _PvpService(dio: dio);
      final bloc = PvpBloc(
        pvpRepository: PvpRepository(
          mapService: _MapService(dio: dio),
          pvpService: service,
        ),
      );
      addTearDown(bloc.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(home: SeasonsPage()),
        ),
      );
      bloc.add(LoadPvpEvent());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Old season'));
      await tester.pumpAndSettle();
      expect(find.text('Rewards'), findsOneWidget);
      service.standingsFailure = unavailable();
      bloc.add(LoadPvpEvent());
      await tester.pumpAndSettle();
      expect(find.text('Rewards'), findsNothing);
      expect(
        find.text('Something went wrong while loading PvP Seasons'),
        findsOneWidget,
      );
      expect(
        find.text('This season standing is no longer available.'),
        findsNothing,
      );
      service.standingsFailure = null;
      await tester.tap(find.text('Click here to try again'));
      await tester.pumpAndSettle();
      expect(find.text('Rewards'), findsOneWidget);
    },
  );

  testWidgets('rank warning and game history error are retryable', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final service = _PvpService(dio: dio)
      ..rankFailure = unavailable()
      ..gamesFailure = unavailable();
    final bloc = PvpBloc(
      pvpRepository: PvpRepository(
        mapService: _MapService(dio: dio),
        pvpService: service,
      ),
    );
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(home: PvpPage()),
      ),
    );
    bloc.add(LoadPvpEvent());
    await tester.pumpAndSettle();
    expect(find.text('Rank 3'), findsOneWidget);
    expect(find.text('PvP rank details are unavailable.'), findsOneWidget);
    expect(find.text('Ranked seasons'), findsOneWidget);
    await tester.tap(find.text('Game history'));
    await tester.pumpAndSettle();
    expect(
      find.text('Something went wrong while loading game history'),
      findsOneWidget,
    );
    expect(find.text('No pvp games found'), findsNothing);
    service
      ..rankFailure = null
      ..gamesFailure = null;
    await tester.tap(find.text('Click here to try again'));
    await tester.pumpAndSettle();
    expect(find.text('Victory'), findsOneWidget);
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('PvP rank details are unavailable.'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  test('matches may omit rating changes without inventing zero', () {
    for (final type in ['None', 'Unranked']) {
      final game = PvpGame.fromJson({..._gameJson, 'rating_type': type});
      expect(game.ratingChange, isNull);
      expect(PvpGame.fromJson(game.toJson()).ratingChange, isNull);
    }
    final ranked = PvpGame.fromJson({
      ..._gameJson,
      'rating_type': 'Ranked',
      'rating_change': -26,
    });
    expect(PvpGame.fromJson(ranked.toJson()).ratingChange, -26);
    expect(
      () => PvpGame.fromJson({..._gameJson, 'rating_change': 'invalid'}),
      throwsA(isA<TypeError>()),
    );
  });

  test(
    'older seasons and unranked games round-trip without optional fields',
    () {
      final standing = PvpStanding.fromJson(_standingJson);
      final season = PvpSeason.fromJson(_seasonJson);
      final game = PvpGame.fromJson(_gameJson);
      expect(PvpStanding.fromJson(standing.toJson()).current.rating, isNull);
      expect(PvpSeason.fromJson(season.toJson()).ranks, isNull);
      expect(PvpGame.fromJson(game.toJson()).season, isNull);
      expect(PvpGame.fromJson(game.toJson()).scores.blue, 20);
      final stats = PvpStandingStats.fromJson({
        'total_points': 1,
        'division': 0,
        'tier': 0,
        'points': 1,
        'repeats': 0,
        'rating': 1200,
        'decay': 50,
      });
      expect(PvpStandingStats.fromJson(stats.toJson()).decay, 50);
    },
  );

  test('hydration preserves matches when map references are missing', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final service = _PvpService(dio: dio);
    final maps = _MapService(dio: dio);
    final repository = PvpRepository(mapService: maps, pvpService: service);
    final data = await repository.getPvpData();
    expect(data.pvpStats!.pvpRankPoints, 1250);
    expect(data.pvpStats!.pvpRankProgressPoints, 250);
    expect(data.pvpStats!.pvpRankPointsNeeded, 500);
    expect(data.pvpStandings!.single.season!.ranks, isNull);
    expect(data.pvpGames!.single.map!.name, 'Spirit Watch');
    service.missingSeason = true;
    final withoutSeason = await repository.getPvpData();
    expect(withoutSeason.seasonMetadataIncomplete, isTrue);
    expect(withoutSeason.pvpStandings!.single.season, isNull);
    expect(withoutSeason.pvpStandings!.single.current.totalPoints, 5);
    expect(withoutSeason.pvpGames!.single.map!.name, 'Spirit Watch');
    service.missingSeason = false;
    service.incompleteSeasons = true;
    expect((await repository.getPvpData()).seasonMetadataIncomplete, isTrue);
    service.incompleteSeasons = false;
    maps.missingMap = true;
    final withoutMap = await repository.getPvpData();
    expect(withoutMap.mapMetadataIncomplete, isTrue);
    expect(withoutMap.pvpGames!.single.map, isNull);
    expect(withoutMap.pvpGames!.single.result, 'Victory');
    expect(withoutMap.pvpStandings!.single.season!.name, 'Old season');
    maps.missingMap = false;
    maps.incomplete = true;
    expect((await repository.getPvpData()).mapMetadataIncomplete, isTrue);
    maps.incomplete = false;
    service.points = 100;
    final inconsistent = await repository.getPvpData();
    expect(inconsistent.pvpStats!.pvpRankPoints, 100);
    expect(inconsistent.pvpStats!.pvpRankProgressPoints, isNull);
  });

  test(
    'mixed season metadata retains and sorts all account standings',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _PvpService(dio: dio)
        ..standings = [
          PvpStanding.fromJson({..._standingJson, 'season_id': 'missing'}),
          PvpStanding.fromJson(_standingJson),
        ];
      final data = await PvpRepository(
        mapService: _MapService(dio: dio),
        pvpService: service,
      ).getPvpData();
      expect(data.seasonMetadataIncomplete, isTrue);
      expect(data.pvpStandings!.map((standing) => standing.seasonId), [
        'old',
        'missing',
      ]);
      expect(data.pvpStandings!.last.current.totalPoints, 5);
      expect(data.pvpStats!.pvpRank, 3);
      expect(data.pvpGames!.single.scores.blue, 20);
    },
  );

  test('map batches isolate failures and reject cancellation', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final requests = <List<int>>[];
    var status = 503;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final ids = options.uri.queryParameters['ids']!
              .split(',')
              .map(int.parse)
              .toList();
          requests.add(ids);
          if (ids.first == 1) {
            handler.reject(
              DioException.badResponse(
                statusCode: status,
                requestOptions: options,
                response: Response(requestOptions: options, statusCode: status),
              ),
            );
            return;
          }
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 206,
              data: [
                {
                  'id': 151,
                  'name': 'Map 151',
                  'min_level': 0,
                  'max_level': 80,
                  'default_floor': 0,
                  'type': 'Pvp',
                  'region_id': 1,
                  'region_name': 'Region',
                  'continent_id': 1,
                  'continent_name': 'Continent',
                },
                {'id': 152},
              ],
            ),
          );
        },
      ),
    );
    final service = MapService(dio: dio);
    final partial = await service.getMaps(List.generate(151, (i) => i + 1));
    expect(partial.maps.single.id, 151);
    expect(partial.incomplete, isTrue);
    expect(requests, hasLength(2));
    requests.clear();
    status = 429;
    final limited = await service.getMaps(List.generate(151, (i) => i + 1));
    expect(limited.maps, isEmpty);
    expect(limited.incomplete, isTrue);
    expect(requests, hasLength(1));
    dio.interceptors.clear();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.cancel,
            ),
          );
        },
      ),
    );
    await expectLater(service.getMaps([1]), throwsA(isA<DioException>()));
  });

  test(
    'season metadata isolates HTTP errors and malformed or partial records',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      var status = 200;
      Object body = [_seasonJson];
      DioExceptionType? failure;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final type = failure;
            if (type != null) {
              handler.reject(DioException(requestOptions: options, type: type));
            } else {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: status,
                  data: body,
                ),
              );
            }
          },
        ),
      );
      final service = PvpService(dio: dio);
      var catalog = await service.getSeasons(['old']);
      expect(catalog.incomplete, isFalse);
      expect(catalog.seasons.single.name, 'Old season');
      status = 206;
      body = [
        _seasonJson,
        {..._seasonJson, 'id': 'bad', 'start': 'invalid'},
        null,
      ];
      catalog = await service.getSeasons(['old', 'bad']);
      expect(catalog.incomplete, isTrue);
      expect(catalog.seasons.single.id, 'old');
      status = 200;
      body = [_seasonJson, _seasonJson];
      catalog = await service.getSeasons(['old']);
      expect(catalog.incomplete, isTrue);
      expect(catalog.seasons, isEmpty);
      body = [
        _seasonJson,
        {..._seasonJson, 'id': 'unexpected'},
      ];
      catalog = await service.getSeasons(['old']);
      expect(catalog.incomplete, isTrue);
      expect(catalog.seasons.single.id, 'old');
      body = {};
      catalog = await service.getSeasons(['old']);
      expect(catalog.incomplete, isTrue);
      status = 503;
      catalog = await service.getSeasons(['old']);
      expect(catalog.incomplete, isTrue);
      failure = DioExceptionType.connectionError;
      expect((await service.getSeasons(['old'])).incomplete, isTrue);
      failure = DioExceptionType.cancel;
      await expectLater(
        service.getSeasons(['old']),
        throwsA(isA<DioException>()),
      );
      failure = DioExceptionType.unknown;
      await expectLater(
        service.getSeasons(['old']),
        throwsA(isA<DioException>()),
      );
      failure = null;
      status = 200;
      body = [_seasonJson];
      expect((await service.getSeasons(['old'])).incomplete, isFalse);
    },
  );

  testWidgets(
    'season standings and open details recover from metadata outage',
    (tester) async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _PvpService(dio: dio)..rating = 1200;
      final bloc = PvpBloc(
        pvpRepository: PvpRepository(
          mapService: _MapService(dio: dio),
          pvpService: service,
        ),
      );
      addTearDown(bloc.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(home: SeasonsPage()),
        ),
      );
      bloc.add(LoadPvpEvent());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Old season'));
      await tester.pumpAndSettle();
      expect(find.text('Rewards'), findsOneWidget);
      service.missingSeason = true;
      bloc.add(LoadPvpEvent());
      await tester.pumpAndSettle();
      expect(find.text('Rewards'), findsNothing);
      expect(
        find.text('Some PvP season details are unavailable.'),
        findsOneWidget,
      );
      expect(find.text('Rating: 1200'), findsOneWidget);
      expect(find.text('Total points: 5'), findsOneWidget);
      service.missingSeason = false;
      await tester.tap(find.text('Retry loading PvP'));
      await tester.pumpAndSettle();
      expect(find.text('Rewards'), findsOneWidget);
      expect(
        find.text('Some PvP season details are unavailable.'),
        findsNothing,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      service.missingSeason = true;
      bloc.add(LoadPvpEvent());
      await tester.pumpAndSettle();
      expect(find.text('Season old (details unavailable)'), findsOneWidget);
      expect(find.text('Rating: 1200'), findsOneWidget);
      expect((bloc.state as LoadedPvpState).pvpGames!.single.result, 'Victory');
      await tester.tap(find.text('Season old (details unavailable)'));
      await tester.pumpAndSettle();
      service.empty = true;
      bloc.add(LoadPvpEvent());
      await tester.pumpAndSettle();
      expect(
        find.text('This season standing is no longer available.'),
        findsOneWidget,
      );
      expect(find.text('Rating: 1200'), findsNothing);
    },
  );

  test(
    'map and season lookups run in parallel and unexpected errors surface',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _PvpService(dio: dio);
      final maps = _MapService(dio: dio)..pending = Completer<void>();
      final repository = PvpRepository(mapService: maps, pvpService: service);
      final loading = repository.getPvpData();
      await Future<void>.delayed(Duration.zero);
      expect(service.seasonCalls, 1);
      maps.pending!.complete();
      expect((await loading).pvpGames!.single.map!.name, 'Spirit Watch');
      maps.failure = StateError('unexpected');
      await expectLater(repository.getPvpData(), throwsStateError);
    },
  );

  testWidgets('missing map shows match details and retry recovers', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final maps = _MapService(dio: dio)..missingMap = true;
    final bloc = PvpBloc(
      pvpRepository: PvpRepository(
        mapService: maps,
        pvpService: _PvpService(dio: dio),
      ),
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere((state) => state is LoadedPvpState);
    bloc.add(LoadPvpEvent());
    await loaded;
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(home: PvpGamesPage()),
      ),
    );
    expect(find.text('Some PvP map details are unavailable.'), findsOneWidget);
    expect(find.text('Map 894 (details unavailable)'), findsOneWidget);
    expect(find.text('Victory'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    maps.missingMap = false;
    final recovered = bloc.stream.firstWhere(
      (state) => state is LoadedPvpState,
    );
    await tester.tap(find.text('Retry loading PvP'));
    await tester.runAsync(() async => recovered);
    await tester.pump();
    expect(find.text('Spirit Watch'), findsOneWidget);
    expect(find.text('Some PvP map details are unavailable.'), findsNothing);
  });

  test('PvP bloc loads and reports repository errors', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final service = _PvpService(dio: dio);
    final bloc = PvpBloc(
      pvpRepository: PvpRepository(
        mapService: _MapService(dio: dio),
        pvpService: service,
      ),
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.where((s) => s is LoadedPvpState).first;
    bloc.add(LoadPvpEvent());
    expect(await loaded, isA<LoadedPvpState>());
    service.failure = StateError('account stats unavailable');
    final error = bloc.stream.where((s) => s is ErrorPvpState).first;
    bloc.add(LoadPvpEvent());
    expect(await error, isA<ErrorPvpState>());
  });

  testWidgets('a season without rating or badges remains accessible', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final bloc = PvpBloc(
      pvpRepository: PvpRepository(
        mapService: _MapService(dio: dio),
        pvpService: _PvpService(dio: dio),
      ),
    );
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(home: SeasonsPage()),
      ),
    );
    bloc.add(LoadPvpEvent());
    await tester.pumpAndSettle();
    expect(find.text('Old season'), findsOneWidget);
    await tester.tap(find.text('Old season'));
    await tester.pumpAndSettle();
    expect(find.text('Rewards'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty PvP histories remain explicit and skip map lookups', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final maps = _MapService(dio: dio);
    final bloc = PvpBloc(
      pvpRepository: PvpRepository(
        mapService: maps,
        pvpService: _PvpService(dio: dio)..empty = true,
      ),
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere((state) => state is LoadedPvpState);
    bloc.add(LoadPvpEvent());
    await loaded;
    expect(maps.calls, 0);
    for (final page in [SeasonsPage(), PvpGamesPage()]) {
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(home: page),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          page is SeasonsPage
              ? 'No ranked seasons with participation found'
              : 'No pvp games found',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'season badges use inclusive upper boundaries and the current tier',
    (tester) async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _PvpService(dio: dio)..seasonRanks = _ranks();
      final bloc = PvpBloc(
        pvpRepository: PvpRepository(
          mapService: _MapService(dio: dio),
          pvpService: service,
        ),
      );
      addTearDown(bloc.close);
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(value: bloc, child: SeasonsPage()),
        ),
      );
      for (final (rating, name, filled) in [
        (0, 'Bronze', 1),
        (699, 'Bronze', 1),
        (700, 'Bronze', 2),
        (899, 'Bronze', 3),
        (900, 'Silver', 1),
        (1199, 'Silver', 3),
        (1200, 'Gold', 1),
        (1300, 'Gold', 2),
        (1499, 'Gold', 3),
        (1500, 'Platinum', 1),
        (1800, 'Legendary', 1),
        (2500, 'Legendary', 3),
      ]) {
        service.rating = rating;
        final loaded = bloc.stream.firstWhere(
          (state) => state is LoadedPvpState,
        );
        bloc.add(LoadPvpEvent());
        await tester.runAsync(() async {
          await loaded;
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        final badge = find.byType(PvpSeasonRankBadge);
        expect(
          tester.widget<PvpSeasonRankBadge>(badge).rank.name,
          name,
          reason: 'Rating $rating',
        );
        final dots = tester
            .widgetList<Container>(
              find.descendant(of: badge, matching: find.byType(Container)),
            )
            .where((widget) => widget.decoration is BoxDecoration);
        expect(
          dots.where(
            (dot) => (dot.decoration! as BoxDecoration).color == Colors.white,
          ),
          hasLength(filled),
          reason: 'Rating $rating',
        );
        expect(tester.takeException(), isNull);
      }
      service
        ..seasonRanks = _ranks(offset: 150)
        ..rating = 1200;
      final historical = bloc.stream.firstWhere(
        (state) => state is LoadedPvpState,
      );
      bloc.add(LoadPvpEvent());
      await tester.runAsync(() async {
        await historical;
      });
      await tester.pump();
      expect(
        tester
            .widget<PvpSeasonRankBadge>(find.byType(PvpSeasonRankBadge))
            .rank
            .name,
        'Silver',
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final status in [403, 503]) {
    testWidgets(
      'PvP reports HTTP $status and retries without losing the account',
      (tester) async {
        final dio = Dio();
        addTearDown(dio.close);
        final service = _PvpService(dio: dio)
          ..failure = DioException(
            requestOptions: RequestOptions(path: '/pvp/stats'),
            response: Response(
              requestOptions: RequestOptions(path: '/pvp/stats'),
              statusCode: status,
            ),
            type: DioExceptionType.badResponse,
          );
        final bloc = PvpBloc(
          pvpRepository: PvpRepository(
            mapService: _MapService(dio: dio),
            pvpService: service,
          ),
        );
        addTearDown(bloc.close);
        await tester.pumpWidget(
          BlocProvider.value(
            value: bloc,
            child: MaterialApp(home: PvpPage()),
          ),
        );
        bloc.add(LoadPvpEvent());
        await tester.pumpAndSettle();
        expect(find.text('PvP statistics are unavailable.'), findsOneWidget);
        service
          ..failure = null
          ..points = 100;
        await tester.tap(find.text('Retry loading PvP'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Ranked seasons'), findsOneWidget);
        expect(find.text('Game history'), findsOneWidget);
        expect(find.text('Rank progress unavailable'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}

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
  int points = 1250;
  Object? failure;
  bool empty = false;
  int? rating;
  List<PvpSeasonRank>? seasonRanks;

  @override
  Future<PvpStats> getStats() async {
    if (failure != null) throw failure!;
    return PvpStats(pvpRank: 3, pvpRankPoints: points, pvpRankRollovers: 0);
  }

  @override
  Future<List<PvpRank>> getRanks() async => [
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
  @override
  Future<List<PvpStanding>> getStandings() async => empty
      ? []
      : [PvpStanding.fromJson(_standingJson)..current.rating = rating];
  @override
  Future<List<PvpGame>> getGames() async =>
      empty ? [] : [PvpGame.fromJson(_gameJson)];
  @override
  Future<List<PvpSeason>> getSeasons(List<String> ids) async => missingSeason
      ? []
      : [PvpSeason.fromJson(_seasonJson)..ranks = seasonRanks];
}

class _MapService extends MapService {
  _MapService({required super.dio});
  bool missingMap = false;
  int calls = 0;
  @override
  Future<List<GameMap>> getMaps(List<int> ids) async {
    calls++;
    return missingMap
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
          ];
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

  test(
    'hydration preserves old seasons and raw rank points; missing references fail',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _PvpService(dio: dio);
      final maps = _MapService(dio: dio);
      final repository = PvpRepository(mapService: maps, pvpService: service);
      final data = await repository.getPvpData();
      expect(data.pvpStats.pvpRankPoints, 1250);
      expect(data.pvpStats.pvpRankProgressPoints, 250);
      expect(data.pvpStats.pvpRankPointsNeeded, 500);
      expect(data.pvpStandings.single.season.ranks, isNull);
      expect(data.pvpGames.single.map.name, 'Spirit Watch');
      service.missingSeason = true;
      await expectLater(repository.getPvpData(), throwsStateError);
      service.missingSeason = false;
      maps.missingMap = true;
      await expectLater(repository.getPvpData(), throwsStateError);
      maps.missingMap = false;
      service.points = 100;
      final inconsistent = await repository.getPvpData();
      expect(inconsistent.pvpStats.pvpRankPoints, 100);
      expect(inconsistent.pvpStats.pvpRankProgressPoints, isNull);
    },
  );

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
    service.missingSeason = true;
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
      MaterialApp(
        home: BlocProvider.value(value: bloc, child: SeasonsPage()),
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
        expect(
          find.text('Something went wrong while loading PvP Statistics'),
          findsOneWidget,
        );
        service
          ..failure = null
          ..points = 100;
        await tester.tap(find.text('Click here to try again'));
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

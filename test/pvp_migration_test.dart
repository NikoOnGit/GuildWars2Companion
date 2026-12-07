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
import 'package:guildwars2_companion/features/pvp/repositories/pvp.dart';
import 'package:guildwars2_companion/features/pvp/services/map.dart';
import 'package:guildwars2_companion/features/pvp/services/pvp.dart';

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
  'rating_change': 0,
  'scores': {'red': 10, 'blue': 20},
};

class _PvpService extends PvpService {
  _PvpService({required super.dio});
  bool missingSeason = false;
  int points = 1250;

  @override
  Future<PvpStats> getStats() async =>
      PvpStats(pvpRank: 3, pvpRankPoints: points, pvpRankRollovers: 0);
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
  Future<List<PvpStanding>> getStandings() async => [
    PvpStanding.fromJson(_standingJson),
  ];
  @override
  Future<List<PvpGame>> getGames() async => [PvpGame.fromJson(_gameJson)];
  @override
  Future<List<PvpSeason>> getSeasons(List<String> ids) async =>
      missingSeason ? [] : [PvpSeason.fromJson(_seasonJson)];
}

class _MapService extends MapService {
  _MapService({required super.dio});
  bool missingMap = false;
  @override
  Future<List<GameMap>> getMaps(List<int> ids) async => missingMap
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

void main() {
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
}

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/dungeon/bloc/dungeon_bloc.dart';
import 'package:guildwars2_companion/features/dungeon/pages/dungeons.dart';
import 'package:guildwars2_companion/features/dungeon/repositories/dungeon.dart';
import 'package:guildwars2_companion/features/dungeon/services/dungeon.dart';
import 'package:guildwars2_companion/features/raid/bloc/raid_bloc.dart';
import 'package:guildwars2_companion/features/raid/pages/raids.dart';
import 'package:guildwars2_companion/features/raid/repositories/raid.dart';
import 'package:guildwars2_companion/features/raid/services/raid.dart';
import 'package:material_ui/material_ui.dart';

class _DungeonService extends DungeonService {
  _DungeonService({required super.dio});
  bool fail = false;
  @override
  Future<List<String>> getCompletedDungeons() async {
    if (fail) throw StateError('dungeon progress unavailable');
    return ['ac_story'];
  }
}

class _RaidService extends RaidService {
  _RaidService({required super.dio});
  bool fail = false;
  @override
  Future<List<String>> getCompletedRaids() async {
    if (fail) throw StateError('raid progress unavailable');
    return ['vale_guardian'];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'bundled dungeons and raids load without retaining account progress',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final dungeons = DungeonRepository(
        dungeonService: _DungeonService(dio: dio),
      );
      final raids = RaidRepository(raidService: _RaidService(dio: dio));
      final completedDungeons = await dungeons.getDungeons(true);
      final completedRaids = await raids.getRaids(true);
      expect(completedDungeons.first.paths.first.completed, isTrue);
      expect(completedRaids.first.checkpoints.first.completed, isTrue);
      final offlineDungeons = await dungeons.getDungeons(false);
      final offlineRaids = await raids.getRaids(false);
      expect(offlineDungeons.first.paths.first.completed, isFalse);
      expect(offlineRaids.first.checkpoints.first.completed, isFalse);
      expect(completedDungeons.first.paths.first.completed, isTrue);
      expect(completedRaids.first.checkpoints.first.completed, isTrue);
    },
  );

  test('dungeon and raid blocs load and surface progress errors', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final dungeonService = _DungeonService(dio: dio);
    final raidService = _RaidService(dio: dio);
    final dungeonBloc = DungeonBloc(
      dungeonRepository: DungeonRepository(dungeonService: dungeonService),
    );
    final raidBloc = RaidBloc(
      raidRepository: RaidRepository(raidService: raidService),
    );
    addTearDown(dungeonBloc.close);
    addTearDown(raidBloc.close);
    final dungeons = dungeonBloc.stream
        .where((s) => s is LoadedDungeonsState)
        .first;
    final raids = raidBloc.stream.where((s) => s is LoadedRaidsState).first;
    dungeonBloc.add(LoadDungeonsEvent(false));
    raidBloc.add(LoadRaidsEvent(false));
    expect(await dungeons, isA<LoadedDungeonsState>());
    expect(await raids, isA<LoadedRaidsState>());
    dungeonService.fail = true;
    raidService.fail = true;
    final dungeonError = dungeonBloc.stream
        .where((s) => s is ErrorDungeonsState)
        .first;
    final raidError = raidBloc.stream.where((s) => s is ErrorRaidsState).first;
    dungeonBloc.add(LoadDungeonsEvent(true));
    raidBloc.add(LoadRaidsEvent(true));
    expect((await dungeonError as ErrorDungeonsState).includeProgress, isTrue);
    expect((await raidError as ErrorRaidsState).includeProgress, isTrue);
  });

  testWidgets('dungeon and raid lists fit dynamic-height rows', (tester) async {
    final dio = Dio();
    addTearDown(dio.close);
    final dungeonService = _DungeonService(dio: dio);
    final raidService = _RaidService(dio: dio);
    await tester.runAsync(() async {
      await dungeonService.getDungeons();
      await raidService.getRaids();
    });
    final dungeonBloc = DungeonBloc(
      dungeonRepository: DungeonRepository(
        dungeonService: dungeonService,
      ),
    );
    final raidBloc = RaidBloc(
      raidRepository: RaidRepository(raidService: raidService),
    );
    addTearDown(dungeonBloc.close);
    addTearDown(raidBloc.close);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: dungeonBloc, child: DungeonsPage()),
      ),
    );
    dungeonBloc.add(LoadDungeonsEvent(true));
    await tester.pumpAndSettle();
    expect(find.text('Ascalonian Catacombs'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: raidBloc, child: RaidsPage()),
      ),
    );
    raidBloc.add(LoadRaidsEvent(true));
    await tester.pumpAndSettle();
    expect(find.text('Spirit Vale'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

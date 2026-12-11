import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/optional_progress.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/configuration/repositories/configuration.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:guildwars2_companion/features/dungeon/bloc/dungeon_bloc.dart';
import 'package:guildwars2_companion/features/dungeon/pages/dungeons.dart';
import 'package:guildwars2_companion/features/dungeon/pages/dungeon.dart';
import 'package:guildwars2_companion/features/dungeon/repositories/dungeon.dart';
import 'package:guildwars2_companion/features/dungeon/services/dungeon.dart';
import 'package:guildwars2_companion/features/raid/bloc/raid_bloc.dart';
import 'package:guildwars2_companion/features/raid/pages/raids.dart';
import 'package:guildwars2_companion/features/raid/pages/raid.dart';
import 'package:guildwars2_companion/features/raid/repositories/raid.dart';
import 'package:guildwars2_companion/features/raid/services/raid.dart';
import 'package:guildwars2_companion/features/world_boss/services/world_boss.dart';
import 'package:material_ui/material_ui.dart';

class _DungeonService extends DungeonService {
  _DungeonService({required super.dio});
  bool fail = false;
  List<String> completed = ['ac_story'];
  int progressCalls = 0;
  @override
  Future<List<String>> getCompletedDungeons() async {
    progressCalls++;
    if (fail) {
      throw DioException(
        requestOptions: RequestOptions(path: '/account/dungeons'),
        type: DioExceptionType.connectionTimeout,
      );
    }
    return completed;
  }
}

class _RaidService extends RaidService {
  _RaidService({required super.dio});
  bool fail = false;
  List<String> completed = ['vale_guardian'];
  int progressCalls = 0;
  @override
  Future<List<String>> getCompletedRaids() async {
    progressCalls++;
    if (fail) {
      throw DioException(
        requestOptions: RequestOptions(path: '/account/raids'),
        type: DioExceptionType.connectionTimeout,
      );
    }
    return completed;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('optional progress isolates only recoverable failures', () async {
    var failures = 0;
    void unavailable() => failures++;
    expect(
      await loadOptionalProgress('Test', () async => [], unavailable),
      isEmpty,
    );
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.badResponse,
    ]) {
      expect(
        await loadOptionalProgress(
          'Test',
          () async => throw DioException(
            requestOptions: RequestOptions(path: '/progress'),
            type: type,
          ),
          unavailable,
        ),
        isNull,
      );
    }
    expect(
      await loadOptionalProgress(
        'Test',
        () async => throw FormatException(),
        unavailable,
      ),
      isNull,
    );
    expect(
      await loadOptionalProgress(
        'Test',
        () async => List<String>.from([42]),
        unavailable,
      ),
      isNull,
    );
    expect(failures, 4);
    for (final type in [DioExceptionType.cancel, DioExceptionType.unknown]) {
      await expectLater(
        loadOptionalProgress(
          'Test',
          () async => throw DioException(
            requestOptions: RequestOptions(path: '/progress'),
            type: type,
          ),
          unavailable,
        ),
        throwsA(isA<DioException>()),
      );
    }
    await expectLater(
      loadOptionalProgress(
        'Test',
        () async => throw StateError('local failure'),
        unavailable,
      ),
      throwsStateError,
    );
    await expectLater(
      loadOptionalProgress('Test', () async => throw FormatException(), null),
      throwsFormatException,
    );
    expect(failures, 4);
  });

  test(
    'Mount Balrior matches weekly clears without leaking reset state',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _RaidService(dio: dio)
        ..completed = ['camp', 'decima', 'ura', 'future_encounter'];
      final repository = RaidRepository(raidService: service);
      final first = (await repository.getRaids(
        true,
      )).singleWhere((raid) => raid.id == 'mount_balrior');
      expect(first.region, 'Wild');
      expect(first.checkpoints.map((checkpoint) => checkpoint.id), [
        'camp',
        'greer',
        'decima',
        'ura',
      ]);
      expect(
        first.checkpoints
            .where((checkpoint) => checkpoint.completed)
            .map((checkpoint) => checkpoint.id),
        ['camp', 'decima', 'ura'],
      );
      service.completed = [];
      final reset = (await repository.getRaids(
        true,
      )).singleWhere((raid) => raid.id == 'mount_balrior');
      expect(
        reset.checkpoints.any((checkpoint) => checkpoint.completed),
        isFalse,
      );
      expect(
        first.checkpoints.where((checkpoint) => checkpoint.completed),
        hasLength(3),
      );
      service.fail = true;
      final restricted = (await repository.getRaids(
        false,
      )).singleWhere((raid) => raid.id == 'mount_balrior');
      expect(
        restricted.checkpoints.any((checkpoint) => checkpoint.completed),
        isFalse,
      );
    },
  );

  testWidgets(
    'new raid is reachable with generic art and explicit API limits',
    (tester) async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _RaidService(dio: dio);
      await tester.runAsync(service.getRaids);
      final bloc = RaidBloc(
        raidRepository: RaidRepository(raidService: service),
      );
      addTearDown(bloc.close);
      await tester.pumpWidget(
        BlocProvider<RaidBloc>.value(
          value: bloc,
          child: MaterialApp(home: RaidsPage()),
        ),
      );
      bloc.add(LoadRaidsEvent(true));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Only raid clears exposed', findRichText: true),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Mount Balrior'),
        400,
        scrollable: find.byType(Scrollable),
      );
      await tester.pumpAndSettle();
      expect(find.text('Greer'), findsOneWidget);
      expect(find.text('Decima'), findsOneWidget);
      final images = tester.widgetList<Image>(find.byType(Image));
      expect(
        images.any(
          (image) =>
              image.image is AssetImage &&
              (image.image as AssetImage).assetName == Assets.buttonHeaderRaids,
        ),
        isTrue,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test(
    'matches path and encounter IDs, clears old progress and skips unauthorized requests',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final dungeonService = _DungeonService(dio: dio)
        ..completed = ['hodgins', 'unknown_future_path'];
      final raidService = _RaidService(dio: dio)
        ..completed = ['gorseval', 'unknown_future_encounter'];
      final dungeons = DungeonRepository(dungeonService: dungeonService);
      final raids = RaidRepository(raidService: raidService);
      final firstDungeons = await dungeons.getDungeons(true);
      final firstRaids = await raids.getRaids(true);
      expect(
        firstDungeons
            .expand((d) => d.paths)
            .where((p) => p.completed)
            .map((p) => p.id),
        ['hodgins'],
      );
      expect(
        firstRaids
            .expand((r) => r.checkpoints)
            .where((c) => c.completed)
            .map((c) => c.id),
        ['gorseval'],
      );
      dungeonService.completed = [];
      raidService.completed = [];
      expect(
        (await dungeons.getDungeons(
          true,
        )).expand((d) => d.paths).any((p) => p.completed),
        isFalse,
      );
      expect(
        (await raids.getRaids(
          true,
        )).expand((r) => r.checkpoints).any((c) => c.completed),
        isFalse,
      );
      dungeonService.fail = true;
      raidService.fail = true;
      await dungeons.getDungeons(false);
      await raids.getRaids(false);
      expect(dungeonService.progressCalls, 2);
      expect(raidService.progressCalls, 2);
      expect(
        firstDungeons.first.paths
            .singleWhere((p) => p.id == 'hodgins')
            .completed,
        isTrue,
      );
      expect(
        firstRaids.first.checkpoints
            .singleWhere((c) => c.id == 'gorseval')
            .completed,
        isTrue,
      );
    },
  );

  test(
    'clear services reject denied, unavailable and malformed responses',
    () async {
      final dio = Dio(BaseOptions(validateStatus: (_) => true));
      addTearDown(dio.close);
      var status = 200;
      Object body = <String>[];
      final requests = <String>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options.path);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: status,
                data: jsonDecode(jsonEncode(body)),
              ),
            );
          },
        ),
      );
      final loaders = {
        '/account/dungeons': DungeonService(dio: dio).getCompletedDungeons,
        '/account/raids': RaidService(dio: dio).getCompletedRaids,
        '/account/worldbosses': WorldBossService(
          dio: dio,
        ).getCompletedWorldBosses,
      };
      for (final entry in loaders.entries) {
        status = 200;
        body = <String>[];
        expect(await entry.value(), isEmpty);
        expect(requests.last, entry.key);
        body = ['hodgins', 'gorseval', 'admiral_taidha_covington'];
        expect(await entry.value(), body);
        body = [null, 123];
        await expectLater(entry.value(), throwsA(isA<TypeError>()));
        for (final code in [403, 503]) {
          status = code;
          body = {'text': 'unavailable'};
          await expectLater(entry.value(), throwsException);
        }
      }
    },
  );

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

  test('dungeon and raid blocs retain lists and recover progress', () async {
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
    final dungeonPartial = dungeonBloc.stream
        .where((s) => s is LoadedDungeonsState)
        .first;
    final raidPartial = raidBloc.stream
        .where((s) => s is LoadedRaidsState)
        .first;
    dungeonBloc.add(LoadDungeonsEvent(true));
    raidBloc.add(LoadRaidsEvent(true));
    final failedDungeons = await dungeonPartial as LoadedDungeonsState;
    final failedRaids = await raidPartial as LoadedRaidsState;
    expect(failedDungeons.includeProgress, isTrue);
    expect(failedRaids.includeProgress, isTrue);
    expect(failedDungeons.progressUnavailable, isTrue);
    expect(failedRaids.progressUnavailable, isTrue);
    expect(failedDungeons.dungeons, isNotEmpty);
    expect(failedRaids.raids, isNotEmpty);
    dungeonService.fail = false;
    raidService.fail = false;
    final dungeonRecovery = dungeonBloc.stream
        .where((state) => state is LoadedDungeonsState)
        .cast<LoadedDungeonsState>()
        .first;
    final raidRecovery = raidBloc.stream
        .where((state) => state is LoadedRaidsState)
        .cast<LoadedRaidsState>()
        .first;
    dungeonBloc.add(LoadDungeonsEvent(true));
    raidBloc.add(LoadRaidsEvent(true));
    final recoveredDungeons = await dungeonRecovery;
    final recoveredRaids = await raidRecovery;
    expect(recoveredDungeons.progressUnavailable, isFalse);
    expect(recoveredRaids.progressUnavailable, isFalse);
    expect(recoveredDungeons.dungeons.first.paths.first.completed, isTrue);
    expect(recoveredRaids.raids.first.checkpoints.first.completed, isTrue);
  });

  testWidgets('clear failure and retry update list and open detail pages', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final config = ConfigurationBloc(
      configurationRepository: ConfigurationRepository(
        configurationService: ConfigurationService(),
      ),
    );
    addTearDown(config.close);
    Widget withConfig(Widget child) => BlocProvider.value(
      value: config,
      child: MaterialApp(home: child),
    );
    final dungeonService = _DungeonService(dio: dio);
    final raidService = _RaidService(dio: dio);
    await tester.runAsync(() async {
      await dungeonService.getDungeons();
      await raidService.getRaids();
    });
    final dungeonBloc = DungeonBloc(
      dungeonRepository: DungeonRepository(dungeonService: dungeonService),
    );
    final raidBloc = RaidBloc(
      raidRepository: RaidRepository(raidService: raidService),
    );
    addTearDown(dungeonBloc.close);
    addTearDown(raidBloc.close);

    await tester.pumpWidget(
      withConfig(BlocProvider.value(value: dungeonBloc, child: DungeonsPage())),
    );
    dungeonService.fail = true;
    dungeonBloc.add(LoadDungeonsEvent(true));
    await tester.pumpAndSettle();
    expect(find.text('Ascalonian Catacombs'), findsOneWidget);
    expect(find.text('Retry clears'), findsOneWidget);
    final dungeon = (dungeonBloc.state as LoadedDungeonsState).dungeons.first;
    await tester.pumpWidget(
      withConfig(
        BlocProvider.value(value: dungeonBloc, child: DungeonPage(dungeon)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Paths'), findsOneWidget);
    expect(find.text('Daily Progress'), findsNothing);
    dungeonService.fail = false;
    await tester.tap(find.text('Retry clears'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Progress'), findsOneWidget);
    expect(find.text('Retry clears'), findsNothing);
    dungeonService.fail = true;
    dungeonBloc.add(LoadDungeonsEvent(true));
    await tester.pumpAndSettle();
    expect(find.text('Daily Progress'), findsNothing);
    expect(find.text('Retry clears'), findsOneWidget);
    expect(
      (dungeonBloc.state as LoadedDungeonsState).dungeons.first.paths.every(
        (path) => !path.completed,
      ),
      isTrue,
    );

    await tester.pumpWidget(
      withConfig(BlocProvider.value(value: raidBloc, child: RaidsPage())),
    );
    raidService.fail = true;
    raidBloc.add(LoadRaidsEvent(true));
    await tester.pumpAndSettle();
    expect(find.text('Spirit Vale'), findsOneWidget);
    expect(find.text('Retry clears'), findsOneWidget);
    final raid = (raidBloc.state as LoadedRaidsState).raids.first;
    await tester.pumpWidget(
      withConfig(BlocProvider.value(value: raidBloc, child: RaidPage(raid))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bosses'), findsOneWidget);
    expect(find.text('Weekly Progress'), findsNothing);
    raidService.fail = false;
    await tester.tap(find.text('Retry clears'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly Progress'), findsOneWidget);
    expect(find.text('Retry clears'), findsNothing);
    raidService.fail = true;
    raidBloc.add(LoadRaidsEvent(true));
    await tester.pumpAndSettle();
    expect(find.text('Weekly Progress'), findsNothing);
    expect(find.text('Retry clears'), findsOneWidget);
    expect(
      (raidBloc.state as LoadedRaidsState).raids.first.checkpoints.every(
        (checkpoint) => !checkpoint.completed,
      ),
      isTrue,
    );
    expect(tester.takeException(), isNull);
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
      dungeonRepository: DungeonRepository(dungeonService: dungeonService),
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
    expect(
      find.textContaining('Daily clears unavailable', findRichText: true),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    dungeonBloc.add(LoadDungeonsEvent(false));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Daily clears unavailable', findRichText: true),
      findsOneWidget,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: raidBloc, child: RaidsPage()),
      ),
    );
    raidBloc.add(LoadRaidsEvent(true));
    await tester.pumpAndSettle();
    expect(find.text('Spirit Vale'), findsOneWidget);
    expect(
      find.textContaining('Weekly clears unavailable', findRichText: true),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    raidBloc.add(LoadRaidsEvent(false));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Weekly clears unavailable', findRichText: true),
      findsOneWidget,
    );
  });
}

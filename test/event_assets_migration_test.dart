import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/configuration/repositories/configuration.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:guildwars2_companion/features/event/bloc/notification_bloc.dart';
import 'package:guildwars2_companion/features/event/models/event_segment.dart';
import 'package:guildwars2_companion/features/event/models/notification.dart';
import 'package:guildwars2_companion/features/event/pages/event.dart';
import 'package:guildwars2_companion/features/event/repositories/notification.dart';
import 'package:guildwars2_companion/features/event/services/notification.dart';
import 'package:guildwars2_companion/features/meta_event/bloc/event_bloc.dart';
import 'package:guildwars2_companion/features/meta_event/models/meta_event.dart';
import 'package:guildwars2_companion/features/meta_event/pages/meta_events.dart';
import 'package:guildwars2_companion/features/meta_event/repositories/event.dart';
import 'package:guildwars2_companion/features/meta_event/services/event.dart';
import 'package:guildwars2_companion/features/world_boss/bloc/world_boss_bloc.dart';
import 'package:guildwars2_companion/features/world_boss/repositories/world_boss.dart';
import 'package:guildwars2_companion/features/world_boss/services/world_boss.dart';
import 'package:guildwars2_companion/features/world_boss/pages/world_bosses.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class _WorldBossService extends WorldBossService {
  _WorldBossService({required super.dio});
  int progressCalls = 0;
  bool fail = false;
  List<String> completed = ['fire_elemental'];
  @override
  Future<List<String>> getCompletedWorldBosses() async {
    progressCalls++;
    if (fail) {
      throw DioException(
        requestOptions: RequestOptions(path: '/account/worldbosses'),
        type: DioExceptionType.connectionTimeout,
      );
    }
    return completed;
  }
}

class _LoadedWorldBossBloc extends WorldBossBloc {
  _LoadedWorldBossBloc({
    required super.eventRepository,
    required super.worldBossRepository,
  }) {
    emit(LoadedWorldbossesState([], false));
  }
}

class _NotificationRepository extends NotificationRepository {
  _NotificationRepository() : super(notificationService: NotificationService());
  @override
  List<ScheduledNotification> getScheduledNotifications() => [];
  @override
  Future<bool> removeExpiredNotifications() async => false;
}

class _LoadedMetaEventBloc extends MetaEventBloc {
  _LoadedMetaEventBloc(List<MetaEventSequence> events)
    : super(
        eventRepository: MetaEventRepository(eventService: EventService()),
      ) {
    emit(LoadedMetaEventsState(events: events));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'new wiki schedules retain UTC starts and next phases across reset',
    () async {
      // Wiki Widget:Event_timer/data.json, reviewed 2026-12-08.
      // Each tuple is first UTC minute, repeat interval, and represented duration.
      final expected = <String, Map<String, (int, int, int)>>{
        'skywatch_archipelago': {'skywatch_wizard': (60, 120, 25)},
        'wizards_tower': {
          'tower_target': (60, 120, 40),
          'tower_both': (100, 120, 15),
          'tower_flight': (115, 120, 25),
        },
        'amnytas': {'amnytas_defense': (0, 120, 25)},
        'janthir_syntri': {'syntri_mists': (30, 120, 25)},
        'bava_nisos': {'bava_voyage': (80, 120, 25)},
        'castora_day_night': {
          'castora_night': (100, 120, 55),
          'castora_dawn': (35, 120, 5),
          'castora_day': (40, 120, 55),
          'castora_dusk': (95, 120, 5),
        },
        'shipwreck_strand': {'shipwreck_rumble': (40, 120, 20)},
        'starlit_weald': {'starlit_secrets': (100, 120, 35)},
        'eternitys_garden': {'garden_shackles': (75, 120, 25)},
        'leyspring_hollows': {'leyspring_depths': (120, 180, 30)},
        'public_convergences': {
          'convergence_balrior': (0, 180, 10),
          'convergence_nexus': (60, 180, 10),
          'convergence_nayos': (90, 180, 10),
        },
      };
      final service = EventService();
      final repository = MetaEventRepository(eventService: service);
      final midnight = DateTime.utc(2026, 12, 31);
      final now = midnight.add(const Duration(hours: 23, minutes: 59));
      for (final entry in expected.entries) {
        final events = await service.getMetaEvents();
        final sequence = events.singleWhere((event) => event.id == entry.key);
        repository.processMetaEventSequence(sequence, now: now);
        for (final phase in entry.value.entries) {
          final (first, interval, duration) = phase.value;
          final segment = sequence.segments.singleWhere(
            (s) => s.id == phase.key,
          );
          final starts = List.generate(
            1440 ~/ interval,
            (index) =>
                midnight.add(Duration(minutes: first + index * interval)),
          );
          expect(segment.times.map((time) => time.toUtc()), starts);
          expect(segment.duration, Duration(minutes: duration));
          final next = [
            ...starts,
            ...starts.map((start) => start.add(const Duration(days: 1))),
          ].firstWhere((start) => start.add(segment.duration).isAfter(now));
          expect(segment.time!.toUtc(), next, reason: phase.key);
        }
      }
    },
  );

  testWidgets('new expansion timer categories expose their events', (
    tester,
  ) async {
    final events = await tester.runAsync(
      () => MetaEventRepository(eventService: EventService()).getMetaEvents(),
    );
    final bloc = _LoadedMetaEventBloc(
      events!
          .where(
            (event) => {
              'amnytas',
              'janthir_syntri',
              'shipwreck_strand',
            }.contains(event.id),
          )
          .toList(),
    );
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider<MetaEventBloc>.value(
        value: bloc,
        child: MaterialApp(home: MetaEventsPage()),
      ),
    );
    await tester.pumpAndSettle();
    for (final entry in {
      'Secrets of the Obscure': 'Amnytas',
      'Janthir Wilds': 'Janthir Syntri',
      'Visions of Eternity': 'Shipwreck Strand',
    }.entries) {
      await tester.ensureVisible(find.text(entry.key));
      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsOneWidget);
      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test(
    'bundled timer assets preserve gaps and give independent schedules',
    () async {
      final service = EventService();
      final first = await service.getMetaEvents();
      final second = await service.getMetaEvents();
      final firstLeyLine = first.firstWhere((s) => s.id == 'ley_line');
      final secondLeyLine = second.firstWhere((s) => s.id == 'ley_line');
      expect(
        firstLeyLine.segments.any((segment) => segment.id == null),
        isTrue,
      );
      firstLeyLine.segments.first.name = 'changed';
      expect(secondLeyLine.segments.first.name, isNull);
      final repository = MetaEventRepository(eventService: service);
      final processed = await repository.getMetaEvents();
      final dayNight = processed.firstWhere((s) => s.id == 'day_night');
      expect(dayNight.segments, hasLength(4));
      expect(
        dayNight.segments.every((s) => s.time != null && s.times.length == 12),
        isTrue,
      );
      final night = dayNight.segments.firstWhere((s) => s.id == 'night');
      final firstNight = night.times.first.toUtc();
      expect(firstNight.hour, 1);
      expect(firstNight.minute, 45);
      expect(night.times.last.toUtc().hour, 23);
      final invalid = MetaEventSequence(
        name: 'Invalid',
        segments: [MetaEventSegment(duration: Duration.zero)],
      );
      expect(
        () => repository.processMetaEventSequence(invalid),
        throwsStateError,
      );
    },
  );

  test(
    'world boss refresh retains progress scope and fresh schedules',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _WorldBossService(dio: dio);
      final eventRepository = MetaEventRepository(eventService: EventService());
      final bloc = WorldBossBloc(
        eventRepository: eventRepository,
        worldBossRepository: WorldBossRepository(worldBossService: service),
      );

      addTearDown(bloc.close);
      var loaded = bloc.stream.where((s) => s is LoadedWorldbossesState).first;
      bloc.add(LoadWorldbossesEvent(true, true));
      final first = await loaded as LoadedWorldbossesState;
      expect(
        first.worldBosses.firstWhere((w) => w.id == 'fire_elemental').completed,
        isTrue,
      );
      expect(first.includeProgress, isTrue);
      expect(first.worldBosses.every((w) => w.segment.time != null), isTrue);
      loaded = bloc.stream.where((s) => s is LoadedWorldbossesState).first;
      bloc.add(LoadWorldbossesEvent(false, null));
      final refreshed = await loaded as LoadedWorldbossesState;
      expect(service.progressCalls, 2);
      expect(
        refreshed.worldBosses
            .firstWhere((w) => w.id == 'fire_elemental')
            .completed,
        isTrue,
      );
      loaded = bloc.stream.where((s) => s is LoadedWorldbossesState).first;
      bloc.add(LoadWorldbossesEvent(true, false));
      final withoutProgress = await loaded as LoadedWorldbossesState;
      expect(withoutProgress.includeProgress, isFalse);
      expect(service.progressCalls, 2);
      expect(withoutProgress.worldBosses.every((w) => !w.completed), isTrue);
      expect(
        first.worldBosses.firstWhere((w) => w.id == 'fire_elemental').completed,
        isTrue,
      );
      service.completed = [];
      loaded = bloc.stream.where((s) => s is LoadedWorldbossesState).first;
      bloc.add(LoadWorldbossesEvent(true, true));
      expect(
        (await loaded as LoadedWorldbossesState).worldBosses.every(
          (w) => !w.completed,
        ),
        isTrue,
      );
      service.fail = true;
      loaded = bloc.stream.where((s) => s is LoadedWorldbossesState).first;
      bloc.add(LoadWorldbossesEvent(true, null));
      final failed = await loaded as LoadedWorldbossesState;
      expect(failed.progressUnavailable, isTrue);
      expect(failed.includeProgress, isTrue);
      expect(failed.worldBosses, isNotEmpty);
      expect(failed.worldBosses.every((w) => w.segment.time != null), isTrue);
      service.fail = false;
      service.completed = ['fire_elemental'];
      loaded = bloc.stream.where((s) => s is LoadedWorldbossesState).first;
      bloc.add(LoadWorldbossesEvent(true, null));
      final recovered = await loaded as LoadedWorldbossesState;
      expect(recovered.progressUnavailable, isFalse);
      expect(
        recovered.worldBosses
            .firstWhere((w) => w.id == 'fire_elemental')
            .completed,
        isTrue,
      );
      loaded = bloc.stream.where((s) => s is LoadedWorldbossesState).first;
      bloc.add(LoadWorldbossesEvent(true, false));
      expect((await loaded as LoadedWorldbossesState).includeProgress, isFalse);
    },
  );

  testWidgets(
    'world bosses explain unavailable clears without progression permission',
    (tester) async {
      final dio = Dio();
      addTearDown(dio.close);
      final config = ConfigurationBloc(
        configurationRepository: ConfigurationRepository(
          configurationService: ConfigurationService(),
        ),
      );

      final bloc = _LoadedWorldBossBloc(
        eventRepository: MetaEventRepository(eventService: EventService()),
        worldBossRepository: WorldBossRepository(
          worldBossService: _WorldBossService(dio: dio),
        ),
      );
      addTearDown(config.close);
      addTearDown(bloc.close);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: config),
            BlocProvider<WorldBossBloc>.value(value: bloc),
          ],
          child: MaterialApp(home: WorldBossesPage()),
        ),
      );
      await tester.pump();
      expect(
        find.textContaining('Daily clears unavailable', findRichText: true),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('world bosses retain timers and retry failed clears', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final service = _WorldBossService(dio: dio)..fail = true;
    await tester.runAsync(() async {
      await service.getWorldBosses();
      await service.getWorldBossSequences();
    });
    final config = ConfigurationBloc(
      configurationRepository: ConfigurationRepository(
        configurationService: ConfigurationService(),
      ),
    );
    final bloc = WorldBossBloc(
      eventRepository: MetaEventRepository(eventService: EventService()),
      worldBossRepository: WorldBossRepository(worldBossService: service),
    );
    addTearDown(config.close);
    addTearDown(bloc.close);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: config),
          BlocProvider.value(value: bloc),
        ],
        child: MaterialApp(home: WorldBossesPage()),
      ),
    );
    bloc.add(LoadWorldbossesEvent(true, true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect((bloc.state as LoadedWorldbossesState).worldBosses, isNotEmpty);
    expect(find.text('Retry clears'), findsOneWidget);
    service.fail = false;
    await tester.tap(find.text('Retry clears'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final recovered = bloc.state as LoadedWorldbossesState;
    expect(recovered.progressUnavailable, isFalse);
    expect(
      recovered.worldBosses
          .firstWhere((w) => w.id == 'fire_elemental')
          .completed,
      isTrue,
    );
    expect(find.text('Retry clears'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test(
    'bundled UTC schedules retain active phases across the year reset',
    () async {
      // Sources: GW2 Wiki, World boss / Global schedule; Day and night.
      final service = EventService();
      final repository = MetaEventRepository(eventService: service);
      final now = DateTime.utc(2026, 12, 31, 23, 59);
      final dio = Dio();
      addTearDown(dio.close);
      final sequences = await WorldBossService(
        dio: dio,
      ).getWorldBossSequences();
      final bosses = sequences.first;
      repository.processMetaEventSequence(bosses, now: now);
      expect(
        bosses.segments
            .singleWhere((s) => s.id == 'admiral_taidha_covington')
            .time!
            .toUtc(),
        DateTime.utc(2027, 1, 1),
      );
      expect(
        bosses.segments
            .singleWhere((s) => s.id == 'fire_elemental')
            .time!
            .toUtc(),
        DateTime.utc(2027, 1, 1, 0, 45),
      );
      for (final instant in [now, DateTime.utc(2027, 1, 1)]) {
        final events = await service.getMetaEvents();
        final dayNight = events.singleWhere((s) => s.id == 'day_night');
        repository.processMetaEventSequence(dayNight, now: instant);
        expect(dayNight.segments.first.id, 'night');
        expect(
          dayNight.segments.first.time!.toUtc(),
          DateTime.utc(2026, 12, 31, 23, 45),
        );
        expect(
          dayNight.segments.singleWhere((s) => s.id == 'dawn').time!.toUtc(),
          DateTime.utc(2027, 1, 1, 0, 25),
        );
      }
    },
  );

  test('meta event bloc handles bundled event loading', () async {
    final bloc = MetaEventBloc(
      eventRepository: MetaEventRepository(eventService: EventService()),
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.where((s) => s is LoadedMetaEventsState).first;
    bloc.add(LoadMetaEventsEvent());
    expect((await loaded as LoadedMetaEventsState).events, isNotEmpty);
  });

  testWidgets('event detail shows the correct header and notification type', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final config = ConfigurationBloc(
      configurationRepository: ConfigurationRepository(
        configurationService: ConfigurationService(),
      ),
    );
    final notifications = NotificationBloc(
      notificationRepository: _NotificationRepository(),
    );
    addTearDown(config.close);
    addTearDown(notifications.close);
    final service = EventService();
    final events = await tester.runAsync(
      () => MetaEventRepository(eventService: service).getMetaEvents(),
    );
    final sequence = events!.firstWhere((s) => s.id == 'day_night');
    final segment = sequence.segments.firstWhere((s) => s.name != null);
    Widget app(Widget page) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: config),
        BlocProvider.value(value: notifications),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...AppLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: page,
      ),
    );
    await tester.pumpWidget(
      app(EventPage(segment: segment, sequence: sequence)),
    );
    await tester.pump();
    expect(find.text(sequence.name), findsOneWidget);
    expect(find.text('Spawn Times'), findsOneWidget);
    expect(segment.type, EventType.META_EVENT);
    final bosses = _WorldBossService(dio: dio);
    final boss = (await tester.runAsync(() => bosses.getWorldBosses()))!.first;
    final bossSegment = MetaEventSegment(
      id: boss.id,
      name: boss.name,
      duration: const Duration(minutes: 15),
      time: DateTime.now(),
      times: [DateTime.now()],
    );
    await tester.pumpWidget(
      app(EventPage(segment: bossSegment, worldBoss: boss)),
    );
    await tester.pump();
    expect(find.text(boss.name), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
    expect(bossSegment.type, EventType.WORLD_BOSS);
  });
}

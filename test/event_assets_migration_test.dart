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
import 'package:guildwars2_companion/features/meta_event/repositories/event.dart';
import 'package:guildwars2_companion/features/meta_event/services/event.dart';
import 'package:guildwars2_companion/features/world_boss/bloc/world_boss_bloc.dart';
import 'package:guildwars2_companion/features/world_boss/repositories/world_boss.dart';
import 'package:guildwars2_companion/features/world_boss/services/world_boss.dart';
import 'package:guildwars2_companion/features/world_boss/pages/world_bosses.dart';
import 'package:material_ui/material_ui.dart';

class _WorldBossService extends WorldBossService {
  _WorldBossService({required super.dio});
  int progressCalls = 0;
  bool fail = false;
  List<String> completed = ['fire_elemental'];
  @override
  Future<List<String>> getCompletedWorldBosses() async {
    progressCalls++;
    if (fail) throw StateError('world boss progress unavailable');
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
      final error = bloc.stream.where((s) => s is ErrorWorldbossesState).first;
      bloc.add(LoadWorldbossesEvent(true, null));
      expect(await error, isA<ErrorWorldbossesState>());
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
      child: MaterialApp(home: page),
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

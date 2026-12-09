import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_category.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_data.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_group.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_progress.dart';
import 'package:guildwars2_companion/features/achievement/pages/achievement.dart';
import 'package:guildwars2_companion/features/achievement/pages/achievement_categories.dart';
import 'package:guildwars2_companion/features/achievement/pages/achievements.dart';
import 'package:guildwars2_companion/features/achievement/repositories/achievement.dart';
import 'package:guildwars2_companion/features/achievement/services/achievement.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/configuration/repositories/configuration.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery_data.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends Fake implements AchievementRepository {
  bool failLoad = false;
  bool failDetails = false;
  bool failProgress = false;
  bool failFavorite = false;
  bool removeCategory = false;
  bool partialData = false;
  int revision = 1;
  int detailCalls = 0;
  int progressCalls = 0;
  int favoriteCalls = 0;
  final favoriteIds = <int>{};
  final progressScopes = <bool>[];
  Completer<void>? pendingLoad;
  final loadStarted = Completer<void>();
  late Achievement achievement;
  late AchievementCategory category;

  @override
  Future<AchievementData> getAchievements(bool includeProgress) async {
    progressScopes.add(includeProgress);
    if (!loadStarted.isCompleted) loadStarted.complete();
    await pendingLoad?.future;
    if (failLoad) throw StateError('Achievements unavailable');
    achievement = Achievement(
      id: 7,
      name: 'Achievement',
      description: 'Details revision $revision',
    )..maxPoints = 10;
    category =
        AchievementCategory(
            id: 1,
            name: 'Category',
            description: '',
            order: 0,
            icon: Assets.progressionAp,
            achievements: [7],
          )
          ..achievementsInfo = [achievement]
          ..unavailableAchievementIds = partialData ? [8] : [];
    return AchievementData(
      dailies: null,
      dailiesTomorrow: null,
      fractalDailies: null,
      achievementGroups: [
        AchievementGroup(
            id: 'group',
            name: 'Group',
            description: '',
            order: 0,
            categories: removeCategory ? [] : [1],
          )
          ..categoriesInfo = removeCategory ? [] : [category]
          ..unavailableCategoryIds = partialData ? [2] : [],
      ],
      achievementPoints: 0,
      achievements: [achievement],
      favoriteAchievements: await getFavoriteAchievements([achievement]),
    );
  }

  @override
  Future<MasteryData> getMasteries(bool includeProgress) async =>
      MasteryData(masteries: [], masteryLevel: includeProgress ? 0 : null);

  @override
  Future<void> loadAchievementDetails(
    Achievement achievement,
    List<Achievement> achievements,
  ) async {
    detailCalls++;
    if (failDetails) throw StateError('Details unavailable');
    achievement.loading = false;
    achievement.loaded = true;
  }

  @override
  Future<void> updateAchievementProgress(Achievement achievement) async {
    progressCalls++;
    if (failProgress) throw StateError('Progress unavailable');
    achievement.progress = AchievementProgress(id: 7, done: true)..points = 10;
    achievement.loading = false;
  }

  @override
  Future<void> setFavoriteAchievement(int id) async {
    favoriteCalls++;
    if (failFavorite) throw StateError('Favorites unavailable');
    favoriteIds.add(id);
  }

  @override
  Future<void> removeFavoriteAchievement(int id) async {
    favoriteCalls++;
    if (failFavorite) throw StateError('Favorites unavailable');
    favoriteIds.remove(id);
  }

  @override
  Future<List<Achievement>> getFavoriteAchievements(
    List<Achievement> achievements,
  ) async {
    for (final entry in achievements) {
      entry.favorite = favoriteIds.contains(entry.id);
    }
    return achievements.where((entry) => entry.favorite).toList();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Repository repository;
  late AchievementBloc bloc;
  late ConfigurationBloc configuration;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final service = ConfigurationService();
    await service.loadConfiguration();
    configuration = ConfigurationBloc(
      configurationRepository: ConfigurationRepository(
        configurationService: service,
      ),
    );
    repository = _Repository();
  });

  tearDown(() async {
    await configuration.close();
  });

  void createBloc() {
    bloc = AchievementBloc(achievementRepository: repository);
    addTearDown(bloc.close);
  }

  Future<void> loadDetails() async {
    createBloc();
    final loaded = bloc.stream.firstWhere(
      (state) => state is LoadedAchievementsState,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await loaded;
    final ready = bloc.stream
        .where((state) => state is LoadedAchievementsState)
        .skip(1)
        .first;
    bloc.add(LoadAchievementDetailsEvent(achievementId: 7));
    await ready;
  }

  Widget app(Widget page) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: bloc),
      BlocProvider.value(value: configuration),
    ],
    child: MaterialApp(home: page),
  );

  Future<void> mountDetails(WidgetTester tester) async {
    createBloc();
    await tester.pumpWidget(
      app(
        AchievementPage(achievement: Achievement(id: 7, name: 'Achievement')),
      ),
    );
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await tester.pumpAndSettle();
  }

  testWidgets('partial achievement sections show errors and retry', (
    tester,
  ) async {
    repository.partialData = true;
    createBloc();
    await tester.pumpWidget(app(AchievementCategoriesPage()));
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Group'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Category'), findsOneWidget);
    expect(
      find.text('Some categories in this group are unavailable.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Category'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Achievement'), findsOneWidget);
    expect(
      find.text('Some achievements in this category are unavailable.'),
      findsOneWidget,
    );
    repository.partialData = false;
    await tester.tap(find.text('Retry loading achievements'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.text('Some achievements in this category are unavailable.'),
      findsNothing,
    );
    expect(find.text('Achievement'), findsOneWidget);
    expect(repository.progressScopes, [true, true]);
  });

  test(
    'full load, detail and favorite events share one ordered queue',
    () async {
      createBloc();
      repository.pendingLoad = Completer<void>();
      final ready = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            state.favoriteAchievements.isNotEmpty,
      );
      bloc.add(LoadAchievementsEvent(includeProgress: true));
      await repository.loadStarted.future;
      bloc
        ..add(LoadAchievementDetailsEvent(achievementId: 7))
        ..add(ChangeFavoriteAchievementEvent(addAchievementId: 7));
      await Future<void>.delayed(Duration.zero);
      expect(repository.detailCalls, 0);
      expect(repository.favoriteCalls, 0);
      repository.pendingLoad!.complete();
      final state = await ready as LoadedAchievementsState;
      expect(state.achievements.single.loaded, isTrue);
      expect(state.includesProgress, isTrue);
    },
  );

  test(
    'detail events cannot restore data after a failed full reload',
    () async {
      await loadDetails();
      repository.failLoad = true;
      final states = <AchievementState>[];
      final subscription = bloc.stream.listen(states.add);
      bloc
        ..add(LoadAchievementsEvent(includeProgress: false))
        ..add(LoadAchievementDetailsEvent(achievementId: 7));
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();
      expect(states.whereType<LoadedAchievementsState>(), isEmpty);
      expect(bloc.state, isA<ErrorAchievementsState>());
      expect((bloc.state as ErrorAchievementsState).includesProgress, isFalse);
      expect(repository.detailCalls, 1);
    },
  );

  testWidgets(
    'open detail rehydrates after full failure and background reload',
    (tester) async {
      await mountDetails(tester);
      repository.failLoad = true;
      bloc.add(LoadAchievementsEvent(includeProgress: true));
      await tester.pumpAndSettle();
      expect(find.text('Click here to try again'), findsOneWidget);
      repository
        ..failLoad = false
        ..revision = 2;
      await tester.tap(find.text('Click here to try again'));
      await tester.pumpAndSettle();
      expect(find.text('Details revision 2'), findsOneWidget);
      expect(repository.detailCalls, 2);
      repository.revision = 3;
      bloc.add(LoadAchievementsEvent(includeProgress: true));
      await tester.pumpAndSettle();
      expect(find.text('Details revision 3'), findsOneWidget);
      expect(repository.detailCalls, 3);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );

  testWidgets('failed detail hydration retries without another full load', (
    tester,
  ) async {
    repository.failDetails = true;
    await mountDetails(tester);
    repository.failDetails = false;
    await tester.tap(find.text('Click here to try again'));
    await tester.pumpAndSettle();
    expect(find.text('Details revision 1'), findsOneWidget);
    expect(repository.progressScopes, [true]);
    expect(repository.detailCalls, 2);
  });

  testWidgets('failed progress refresh retries progress, not detail metadata', (
    tester,
  ) async {
    await mountDetails(tester);
    repository.failProgress = true;
    bloc.add(RefreshAchievementProgressEvent(achievementId: 7));
    await tester.pumpAndSettle();
    expect(find.text('Click here to try again'), findsOneWidget);
    repository.failProgress = false;
    await tester.tap(find.text('Click here to try again'));
    await tester.pumpAndSettle();
    expect(find.text('10 / 10'), findsOneWidget);
    expect(repository.progressCalls, 2);
    expect(repository.detailCalls, 1);
  });

  for (final remove in [false, true]) {
    testWidgets(
      'failed favorite ${remove ? 'removal' : 'addition'} retries save',
      (tester) async {
        if (remove) repository.favoriteIds.add(7);
        await mountDetails(tester);
        repository.failFavorite = true;
        await tester.tap(find.byIcon(remove ? Icons.star : Icons.star_border));
        await tester.pumpAndSettle();
        expect(repository.achievement.favorite, remove);
        expect(find.text('Click here to try again'), findsOneWidget);
        repository.failFavorite = false;
        await tester.tap(find.text('Click here to try again'));
        await tester.pumpAndSettle();
        expect(repository.achievement.favorite, !remove);
        expect(repository.favoriteCalls, 2);
        expect(repository.detailCalls, 1);
        expect(
          find.byIcon(remove ? Icons.star_border : Icons.star),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('removed category stays recoverable rather than throwing', (
    tester,
  ) async {
    await mountDetails(tester);
    await tester.pumpWidget(app(AchievementsPage(repository.category)));
    repository.removeCategory = true;
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.text('Something went wrong while loading the achievement category'),
      findsOneWidget,
    );
    repository.removeCategory = false;
    await tester.tap(find.text('Click here to try again'));
    await tester.pumpAndSettle();
    expect(find.text('Achievement'), findsOneWidget);
  });

  test(
    'favorite retries remain idempotent and remove legacy duplicates',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = AchievementService(dio: dio);
      await service.setFavoriteAchievement(7);
      await service.setFavoriteAchievement(7);
      expect(await service.getFavoriteAchievements(), [7]);
      SharedPreferences.setMockInitialValues({
        'favorite_achievements': ['7', '7', '8'],
      });
      await service.removeFavoriteAchievement(7);
      expect(await service.getFavoriteAchievements(), [8]);
    },
  );
}

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/themes/dark.dart';
import 'package:guildwars2_companion/core/themes/light.dart';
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
import 'package:guildwars2_companion/features/achievement/pages/progression.dart';
import 'package:guildwars2_companion/features/achievement/repositories/achievement.dart';
import 'package:guildwars2_companion/features/achievement/services/achievement.dart';
import 'package:guildwars2_companion/features/achievement/widgets/unavailable_card.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/configuration/repositories/configuration.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery_data.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery.dart';
import 'package:guildwars2_companion/features/mastery/pages/mastery_levels.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends Fake implements AchievementRepository {
  bool failLoad = false;
  bool failMasteries = false;
  bool failDetails = false;
  bool failProgress = false;
  bool failFavorite = false;
  bool incompleteItems = false;
  bool incompleteSkins = false;
  bool incompleteMinis = false;
  bool incompleteTitles = false;
  bool removeCategory = false;
  bool partialData = false;
  bool incompleteCatalog = false;
  bool progressUnavailable = false;
  bool withProgress = false;
  bool categoriesUnavailable = false;
  bool definitionsIncomplete = false;
  bool groupsUnavailable = false;
  int revision = 1;
  int detailCalls = 0;
  int progressCalls = 0;
  int favoriteCalls = 0;
  final favoriteIds = <int>{};
  final progressScopes = <bool>[];
  final masteryScopes = <bool>[];
  Completer<void>? pendingLoad;
  Completer<void>? pendingMasteries;
  final loadStarted = Completer<void>();
  late Achievement achievement;
  late AchievementCategory category;

  @override
  Future<AchievementData> getAchievements(bool includeProgress) async {
    progressScopes.add(includeProgress);
    final loadRevision = revision;
    if (!loadStarted.isCompleted) loadStarted.complete();
    await pendingLoad?.future;
    if (failLoad) throw StateError('Achievements unavailable');
    achievement = Achievement(
      id: 7,
      name: 'Achievement',
      description: 'Details revision $loadRevision',
    )..maxPoints = 10;
    if (includeProgress && withProgress && !progressUnavailable) {
      achievement.progress = AchievementProgress(id: 7, done: true)
        ..points = 10;
    }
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
      achievementGroups: groupsUnavailable
          ? []
          : [
              AchievementGroup(
                  id: 'group',
                  name: 'Group',
                  description: '',
                  order: 0,
                  categories: removeCategory ? [] : [1],
                )
                ..categoriesInfo = removeCategory || categoriesUnavailable
                    ? []
                    : [category]
                ..unavailableCategoryIds = categoriesUnavailable
                    ? [1]
                    : partialData
                    ? [2]
                    : [],
            ],
      achievementPoints: incompleteCatalog || progressUnavailable ? null : 0,
      incompleteCatalog: incompleteCatalog,
      progressUnavailable: progressUnavailable,
      categoriesUnavailable: categoriesUnavailable,
      definitionsIncomplete: definitionsIncomplete,
      groupsUnavailable: groupsUnavailable,
      achievements: categoriesUnavailable || definitionsIncomplete
          ? []
          : [achievement],
      favoriteAchievements: await getFavoriteAchievements(
        categoriesUnavailable || definitionsIncomplete ? [] : [achievement],
      ),
    );
  }

  @override
  Future<MasteryData> getMasteries(bool includeProgress) async {
    masteryScopes.add(includeProgress);
    await pendingMasteries?.future;
    if (failMasteries) throw StateError('Masteries unavailable');
    return MasteryData(masteries: [], masteryLevel: includeProgress ? 0 : null);
  }

  @override
  Future<void> loadAchievementDetails(
    Achievement achievement,
    List<Achievement> achievements,
  ) async {
    detailCalls++;
    if (failDetails) throw StateError('Details unavailable');
    achievement.itemDetailsIncomplete = incompleteItems;
    achievement.skinDetailsIncomplete = incompleteSkins;
    achievement.miniDetailsIncomplete = incompleteMinis;
    achievement.titleDetailsIncomplete = incompleteTitles;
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
      (state) =>
          state is LoadedAchievementsState &&
          state.achievementStatus == ProgressionDataStatus.available &&
          state.masteryStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await loaded;
    final ready = bloc.stream.firstWhere(
      (state) =>
          state is LoadedAchievementsState &&
          state.achievements.any((achievement) => achievement.loaded),
    );
    bloc.add(LoadAchievementDetailsEvent(achievementId: 7));
    await ready;
  }

  Widget app(Widget page, {Locale locale = const Locale('en')}) =>
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider.value(value: configuration),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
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

  testWidgets('unavailable card stays readable and retries on narrow screens', (
    tester,
  ) async {
    createBloc();
    final loaded = bloc.stream.firstWhere(
      (state) =>
          state is LoadedAchievementsState &&
          state.achievementStatus == ProgressionDataStatus.available &&
          state.masteryStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await loaded;
    tester.view.physicalSize = const Size(280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const message =
        'Some favorites may be unavailable because achievement categories could not be loaded.';
    for (final theme in [lightTheme, darkTheme]) {
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            theme: theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: const Scaffold(
              body: SingleChildScrollView(
                child: AchievementUnavailableCard(message: message),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(find.text('Some data is unavailable'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
      expect(tester.takeException(), isNull);
      final background = tester.widget<Card>(find.byType(Card)).color!;
      for (final label in [
        message,
        'Some data is unavailable',
        'Retry loading achievements',
      ]) {
        final text = tester.widget<RichText>(
          find.descendant(
            of: find.text(label),
            matching: find.byType(RichText),
          ),
        );
        final color = Color.alphaBlend(text.text.style!.color!, background);
        final first = color.computeLuminance();
        final second = background.computeLuminance();
        final lighter = first > second ? first : second;
        final darker = first < second ? first : second;
        expect(
          (lighter + 0.05) / (darker + 0.05),
          greaterThanOrEqualTo(4.5),
          reason: '${theme.brightness}: $label',
        );
      }
      final before = repository.progressScopes.length;
      await tester.ensureVisible(find.text('Retry loading achievements'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry loading achievements'));
      await tester.pumpAndSettle();
      expect(repository.progressScopes.length, before + 1);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('achievement mini warning retries details and recovers', (
    tester,
  ) async {
    repository.incompleteMinis = true;
    await mountDetails(tester);
    expect(
      find.text('Some achievement mini details are unavailable.'),
      findsOneWidget,
    );
    final initialCalls = repository.detailCalls;
    repository.incompleteMinis = false;
    await tester.tap(find.text('Retry mini details'));
    await tester.pumpAndSettle();
    expect(repository.detailCalls, initialCalls + 1);
    expect(
      find.text('Some achievement mini details are unavailable.'),
      findsNothing,
    );
  });

  testWidgets('achievement skin warning retries details and recovers', (
    tester,
  ) async {
    repository.incompleteSkins = true;
    await mountDetails(tester);
    expect(
      find.text('Some achievement skin details are unavailable.'),
      findsOneWidget,
    );
    final initialCalls = repository.detailCalls;
    repository.incompleteSkins = false;
    await tester.tap(find.text('Retry skin details'));
    await tester.pumpAndSettle();
    expect(repository.detailCalls, initialCalls + 1);
    expect(
      find.text('Some achievement skin details are unavailable.'),
      findsNothing,
    );
  });

  testWidgets('achievement item warning retries details and recovers', (
    tester,
  ) async {
    repository.incompleteItems = true;
    await mountDetails(tester);
    expect(
      find.text('Some achievement item details are unavailable.'),
      findsOneWidget,
    );
    final initialCalls = repository.detailCalls;
    repository.incompleteItems = false;
    await tester.tap(find.text('Retry item details'));
    await tester.pumpAndSettle();
    expect(repository.detailCalls, initialCalls + 1);
    expect(
      find.text('Some achievement item details are unavailable.'),
      findsNothing,
    );
  });

  testWidgets('achievement title warning retries details and recovers', (
    tester,
  ) async {
    repository.incompleteTitles = true;
    await mountDetails(tester);
    expect(
      find.text('Some achievement title details are unavailable.'),
      findsOneWidget,
    );
    final initialCalls = repository.detailCalls;
    repository.incompleteTitles = false;
    await tester.tap(find.text('Retry title details'));
    await tester.pumpAndSettle();
    expect(repository.detailCalls, initialCalls + 1);
    expect(
      find.text('Some achievement title details are unavailable.'),
      findsNothing,
    );
  });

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

  test('favorite changes preserve incomplete-definition state', () async {
    repository.definitionsIncomplete = true;
    createBloc();
    final loaded = bloc.stream.firstWhere(
      (state) =>
          state is LoadedAchievementsState &&
          state.achievementStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: false));
    await loaded;
    final changed = bloc.stream.firstWhere(
      (state) =>
          state is LoadedAchievementsState && repository.favoriteCalls == 1,
    );
    bloc.add(ChangeFavoriteAchievementEvent(addAchievementId: 7));
    final state = await changed as LoadedAchievementsState;
    expect(state.definitionsIncomplete, isTrue);
    expect(state.includesProgress, isFalse);
  });

  testWidgets('incomplete catalog shows a retry without reloading masteries', (
    tester,
  ) async {
    repository.incompleteCatalog = true;
    createBloc();
    await tester.pumpWidget(app(AchievementCategoriesPage()));
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await tester.pumpAndSettle();
    expect(find.text('Group'), findsOneWidget);
    expect(
      find.text('Some achievement groups or categories are unavailable.'),
      findsOneWidget,
    );
    expect((bloc.state as LoadedAchievementsState).achievementPoints, isNull);
    bloc.add(ChangeFavoriteAchievementEvent(addAchievementId: 7));
    await tester.pumpAndSettle();
    expect(
      find.text('Some achievement groups or categories are unavailable.'),
      findsOneWidget,
    );
    repository.incompleteCatalog = false;
    await tester.tap(find.text('Retry loading achievements'));
    await tester.pumpAndSettle();
    expect(
      find.text('Some achievement groups or categories are unavailable.'),
      findsNothing,
    );
    expect(repository.progressScopes, [true, true]);
    expect(repository.masteryScopes, [true]);
  });

  testWidgets(
    'open achievement shows public details during progress outage and recovers',
    (tester) async {
      repository.withProgress = true;
      await mountDetails(tester);
      expect(find.text('10 / 10'), findsOneWidget);
      repository.progressUnavailable = true;
      bloc.add(LoadAchievementsEvent(includeProgress: true));
      await tester.pumpAndSettle();
      expect(find.text('Achievement progress is unavailable.'), findsOneWidget);
      expect(find.text('Details revision 1'), findsOneWidget);
      expect(find.text('10 / 10'), findsNothing);
      repository.progressUnavailable = false;
      await tester.tap(find.text('Retry loading achievements'));
      await tester.pumpAndSettle();
      expect(find.text('Achievement progress is unavailable.'), findsNothing);
      expect(find.text('10 / 10'), findsOneWidget);
      expect(repository.progressScopes, [true, true, true]);
      expect(repository.masteryScopes, [true, true]);
    },
  );

  for (final failedCategories in [false, true]) {
    testWidgets(
      'open category recovers from ${failedCategories ? 'category' : 'group'} outage',
      (tester) async {
        await mountDetails(tester);
        await tester.pumpWidget(app(AchievementsPage(repository.category)));
        repository
          ..groupsUnavailable = !failedCategories
          ..categoriesUnavailable = failedCategories;
        bloc.add(LoadAchievementsEvent(includeProgress: true));
        await tester.pumpAndSettle();
        expect(
          find.text(
            failedCategories
                ? 'Achievement categories are unavailable.'
                : 'Achievement groups are unavailable.',
          ),
          findsOneWidget,
        );
        repository
          ..groupsUnavailable = false
          ..categoriesUnavailable = false;
        await tester.tap(find.text('Retry loading achievements'));
        await tester.pumpAndSettle();
        expect(find.text('Achievement'), findsOneWidget);
        expect(repository.progressScopes, [true, true, true]);
        expect(repository.masteryScopes, [true, true]);
      },
    );
  }

  testWidgets('open achievement remains recoverable during a category outage', (
    tester,
  ) async {
    await mountDetails(tester);
    repository.categoriesUnavailable = true;
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This achievement is unavailable because achievement categories could not be loaded.',
      ),
      findsOneWidget,
    );
    expect(find.text('This achievement is no longer available.'), findsNothing);
    repository.categoriesUnavailable = false;
    await tester.tap(find.text('Retry loading achievements'));
    await tester.pumpAndSettle();
    expect(find.text('Details revision 1'), findsOneWidget);
    expect(repository.progressScopes, [true, true, true]);
    expect(repository.masteryScopes, [true, true]);
  });

  testWidgets('open achievement recovers when its definition is missing', (
    tester,
  ) async {
    await mountDetails(tester);
    repository.definitionsIncomplete = true;
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await tester.pumpAndSettle();
    expect(
      find.text('This achievement definition is unavailable.'),
      findsOneWidget,
    );
    expect(find.text('This achievement is no longer available.'), findsNothing);
    repository.definitionsIncomplete = false;
    await tester.tap(find.text('Retry loading achievements'));
    await tester.pumpAndSettle();
    expect(find.text('Details revision 1'), findsOneWidget);
    expect(repository.progressScopes, [true, true, true]);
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
      final state = bloc.state as LoadedAchievementsState;
      expect(state.achievementStatus, ProgressionDataStatus.unavailable);
      expect(state.masteryStatus, ProgressionDataStatus.available);
      expect(state.achievements, isEmpty);
      expect(state.includesProgress, isFalse);
      expect(
        states
            .skipWhile((state) => state is! LoadingAchievementsState)
            .whereType<LoadedAchievementsState>()
            .every((state) => state.achievements.isEmpty),
        isTrue,
      );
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
      expect(find.text('Achievements are unavailable.'), findsOneWidget);
      repository
        ..failLoad = false
        ..revision = 2;
      await tester.tap(find.text('Try again'));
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

  test(
    'sections load concurrently and achievements stay usable while mastery waits',
    () async {
      createBloc();
      repository.pendingMasteries = Completer<void>();
      final achievementReady = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            state.achievementStatus == ProgressionDataStatus.available,
      );
      bloc.add(LoadAchievementsEvent(includeProgress: true));
      final state = await achievementReady as LoadedAchievementsState;
      expect(repository.masteryScopes, [true]);
      expect(state.masteryStatus, ProgressionDataStatus.loading);
      final detailReady = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            state.achievements.any((achievement) => achievement.loaded),
      );
      bloc.add(LoadAchievementDetailsEvent(achievementId: 7));
      await detailReady;
      expect(repository.detailCalls, 1);
      repository.pendingMasteries!.complete();
    },
  );

  test(
    'section failures and retries preserve the other section and scope',
    () async {
      createBloc();
      repository.failLoad = true;
      repository.failMasteries = true;
      final bothFailed = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            state.achievementStatus == ProgressionDataStatus.unavailable &&
            state.masteryStatus == ProgressionDataStatus.unavailable,
      );
      bloc.add(LoadAchievementsEvent(includeProgress: true));
      final failed = await bothFailed as LoadedAchievementsState;
      expect(failed.achievementPoints, isNull);
      expect(failed.masteryLevel, isNull);

      repository.failMasteries = false;
      final masteriesReady = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            state.masteryStatus == ProgressionDataStatus.available,
      );
      bloc.add(RetryMasteriesEvent());
      final masteryState = await masteriesReady as LoadedAchievementsState;
      expect(masteryState.achievementStatus, ProgressionDataStatus.unavailable);
      expect(masteryState.masteryLevel, 0);
      expect(repository.progressScopes, [true]);

      repository.failLoad = false;
      final achievementsReady = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            state.achievementStatus == ProgressionDataStatus.available,
      );
      bloc.add(RetryAchievementsEvent());
      final recovered = await achievementsReady as LoadedAchievementsState;
      expect(recovered.masteryStatus, ProgressionDataStatus.available);
      expect(recovered.masteryLevel, 0);
      expect(recovered.achievements.single.id, 7);
      expect(repository.progressScopes, [true, true]);
      expect(repository.masteryScopes, [true, true]);
    },
  );

  test(
    'mastery failure leaves achievements usable and retry does not reload them',
    () async {
      createBloc();
      repository.failMasteries = true;
      final partial = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            state.achievementStatus == ProgressionDataStatus.available &&
            state.masteryStatus == ProgressionDataStatus.unavailable,
      );
      bloc.add(LoadAchievementsEvent(includeProgress: false));
      final before = await partial as LoadedAchievementsState;
      repository.failMasteries = false;
      final ready = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            state.masteryStatus == ProgressionDataStatus.available,
      );
      bloc.add(RetryMasteriesEvent());
      final after = await ready as LoadedAchievementsState;
      expect(identical(after.achievements, before.achievements), isTrue);
      expect(after.includesProgress, isFalse);
      expect(repository.progressScopes, [false]);
      expect(repository.masteryScopes, [false, false]);
    },
  );

  test(
    'a later mastery result does not dismiss an achievement operation error',
    () async {
      createBloc();
      repository.pendingMasteries = Completer<void>();
      repository.failDetails = true;
      final achievementReady = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            state.achievementStatus == ProgressionDataStatus.available,
      );
      bloc.add(LoadAchievementsEvent(includeProgress: true));
      await achievementReady;
      final detailFailed = bloc.stream.firstWhere(
        (state) => state is LoadedAchievementsState && state.hasError,
      );
      bloc.add(LoadAchievementDetailsEvent(achievementId: 7));
      await detailFailed;
      final masteriesReady = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            state.masteryStatus == ProgressionDataStatus.available,
      );
      repository.pendingMasteries!.complete();
      final state = await masteriesReady as LoadedAchievementsState;
      expect(state.hasError, isTrue);
      expect(state.retryEvent, isA<LoadAchievementDetailsEvent>());
    },
  );

  test(
    'late results from an older load cannot replace the current scope',
    () async {
      createBloc();
      final oldLoad = Completer<void>();
      repository.pendingLoad = oldLoad;
      bloc.add(LoadAchievementsEvent(includeProgress: true));
      await repository.loadStarted.future;
      repository
        ..pendingLoad = null
        ..revision = 2;
      final masteryReady = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            !state.includesProgress &&
            state.masteryStatus == ProgressionDataStatus.available,
      );
      final current = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            !state.includesProgress &&
            state.achievementStatus == ProgressionDataStatus.available,
      );
      bloc.add(LoadAchievementsEvent(includeProgress: false));
      await masteryReady;
      oldLoad.complete();
      await current;
      await Future<void>.delayed(Duration.zero);
      final state = bloc.state as LoadedAchievementsState;
      expect(state.includesProgress, isFalse);
      expect(state.achievements.single.description, 'Details revision 2');
    },
  );

  test('late mastery results cannot replace a newer scope', () async {
    createBloc();
    final oldMasteries = Completer<void>();
    repository.pendingMasteries = oldMasteries;
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await repository.loadStarted.future;
    repository.pendingMasteries = null;
    final current = bloc.stream.firstWhere(
      (state) =>
          state is LoadedAchievementsState &&
          !state.includesProgress &&
          state.masteryStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: false));
    await current;
    oldMasteries.complete();
    await Future<void>.delayed(Duration.zero);
    final state = bloc.state as LoadedAchievementsState;
    expect(state.includesProgress, isFalse);
    expect(state.masteryLevel, isNull);
  });

  testWidgets('removed mastery track is handled without throwing', (
    tester,
  ) async {
    createBloc();
    final ready = bloc.stream.firstWhere(
      (state) =>
          state is LoadedAchievementsState &&
          state.masteryStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: false));
    await ready;
    final mastery = Mastery(
      id: 1,
      name: 'Old mastery',
      requirement: '',
      order: 0,
      background: '',
      region: 'Tyria',
      levels: [],
    );
    await tester.pumpWidget(app(MasteryLevelsPage(mastery)));
    expect(find.text('This mastery is no longer available.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mastery detail shows a retry on outage', (tester) async {
    createBloc();
    repository.failMasteries = true;
    final failed = bloc.stream.firstWhere(
      (state) =>
          state is LoadedAchievementsState &&
          state.masteryStatus == ProgressionDataStatus.unavailable,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await failed;
    final mastery = Mastery(
      id: 1,
      name: 'Old mastery',
      requirement: '',
      order: 0,
      background: '',
      region: 'Tyria',
      levels: [],
    );
    await tester.pumpWidget(app(MasteryLevelsPage(mastery)));
    expect(find.text('Masteries are unavailable.'), findsOneWidget);
    repository.failMasteries = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('This mastery is no longer available.'), findsOneWidget);
    expect(repository.progressScopes, [true]);
    expect(repository.masteryScopes, [true, true]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('progression navigation and mastery retry use French', (
    tester,
  ) async {
    repository.failMasteries = true;
    createBloc();
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(app(ProgressionPage(), locale: const Locale('fr')));
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await tester.pumpAndSettle();
    expect(find.text('Succès favoris'), findsOneWidget);
    expect(find.text('Maîtrises'), findsOneWidget);
    expect(find.text('Les maîtrises sont indisponibles.'), findsOneWidget);
    repository.failMasteries = false;
    await tester.tap(find.text('Réessayer').last);
    await tester.pumpAndSettle();
    expect(find.text('Les maîtrises sont indisponibles.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('progression keeps the working section and Vault visible', (
    tester,
  ) async {
    repository.failMasteries = true;
    createBloc();
    await tester.pumpWidget(app(ProgressionPage()));
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await tester.pumpAndSettle();
    expect(find.text("Wizard's Vault"), findsOneWidget);
    expect(find.text('Daily achievements'), findsNothing);
    expect(find.text('Masteries are unavailable.'), findsOneWidget);
    await tester.tap(find.text('Achievements'));
    await tester.pumpAndSettle();
    expect(find.text('Group'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    repository.failMasteries = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Masteries are unavailable.'), findsNothing);
    expect(repository.progressScopes, [true]);
    expect(repository.masteryScopes, [true, true]);
  });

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

import 'dart:convert';
import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/themes/dark.dart';
import 'package:guildwars2_companion/core/themes/light.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_category.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_group.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_progress.dart';
import 'package:guildwars2_companion/features/achievement/models/daily.dart';
import 'package:guildwars2_companion/features/achievement/pages/dailies.dart';
import 'package:guildwars2_companion/features/achievement/pages/achievement_categories.dart';
import 'package:guildwars2_companion/features/achievement/pages/favorite_achievements.dart';
import 'package:guildwars2_companion/features/achievement/repositories/achievement.dart';
import 'package:guildwars2_companion/features/achievement/services/achievement.dart';
import 'package:guildwars2_companion/features/achievement/widgets/achievement_button.dart';
import 'package:guildwars2_companion/features/achievement/widgets/bits_card.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/configuration/repositories/configuration.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery_progress.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _localizedApp(Widget home) => MaterialApp(
  localizationsDelegates: const [
    ...GlobalMaterialLocalizations.delegates,
    ...AppLocalizations.localizationsDelegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

class _HttpAdapter implements HttpClientAdapter {
  int statusCode = 404;
  String body = '{}';
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _AchievementService extends AchievementService {
  _AchievementService(Dio dio) : super(dio: dio);

  bool failToday = false;
  Object? todayError;
  bool failTomorrow = false;
  bool failGroups = false;
  Object? groupsError;
  Object? categoriesError;
  bool failFractals = false;
  bool detailsLoaded = false;
  final missingAchievementIds = <int>{};
  final favoriteIds = <int>[];
  bool missingCategory = false;
  bool incompleteGroups = false;
  bool incompleteCategories = false;
  Object? progressError;
  int progressCalls = 0;
  List<AchievementProgress>? progressOverride;
  Completer<void>? pendingGroups;
  AchievementCatalog<AchievementGroup>? groupsOverride;
  AchievementCatalog<AchievementCategory>? categoriesOverride;
  FractalDailies fractals = FractalDailies(today: null, tomorrow: null);

  @override
  Future<void> loadCachedData() async {}

  @override
  Future<AchievementCatalog<AchievementGroup>> getAchievementGroups() async {
    await pendingGroups?.future;
    if (failGroups) throw StateError('groups unavailable');
    final error = groupsError;
    if (error != null) throw error;
    if (groupsOverride != null) return groupsOverride!;
    return AchievementCatalog(
      incomplete: incompleteGroups,
      entries: [
        AchievementGroup(
          id: 'group',
          name: 'Group',
          description: '',
          order: 0,
          categories: [1, if (missingCategory) 99],
        ),
      ],
    );
  }

  @override
  Future<AchievementCatalog<AchievementCategory>>
  getAchievementCategories() async {
    final error = categoriesError;
    if (error != null) throw error;
    return categoriesOverride ??
        AchievementCatalog(
          incomplete: incompleteCategories,
          entries: [
            AchievementCategory(
              id: 1,
              name: 'Category',
              description: '',
              order: 0,
              icon: '',
              achievements: [1, if (missingAchievementIds.isNotEmpty) 5],
            ),
          ],
        );
  }

  @override
  Future<DailyGroup> getDailies({bool tomorrow = false}) async {
    final error = todayError;
    if (!tomorrow && error != null) throw error;
    if (tomorrow ? failTomorrow : failToday) {
      throw DioException(requestOptions: RequestOptions(path: '/daily'));
    }
    return DailyGroup(pve: [Daily(id: 2, requiredAccess: [])]);
  }

  @override
  Future<FractalDailies> getFractalDailies() async {
    if (failFractals) {
      throw DioException(requestOptions: RequestOptions(path: '/fractals'));
    }
    return fractals;
  }

  @override
  Future<List<AchievementProgress>> getAchievementProgress() async {
    progressCalls++;
    final error = progressError;
    if (error != null) throw error;
    if (progressOverride != null) return progressOverride!;
    return [
      AchievementProgress(id: 1, done: true),
      AchievementProgress(id: 3, done: true),
      AchievementProgress(id: 4, done: true),
    ];
  }

  @override
  Future<List<Achievement>> getAchievements(List<int> ids) async => ids
      .where((id) => !missingAchievementIds.contains(id))
      .map(
        (id) =>
            Achievement(id: id, name: 'Achievement $id')
              ..loaded = detailsLoaded,
      )
      .toList();

  @override
  Future<List<int>> getFavoriteAchievements() async => favoriteIds;

  @override
  Future<List<Mastery>> getMasteries() async => [];

  @override
  Future<List<MasteryProgress>?> getMasteryProgress() async => [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Dio dio;
  late _AchievementService service;
  late AchievementRepository repository;

  setUp(() {
    dio = Dio();
    service = _AchievementService(dio);
    repository = AchievementRepository(
      achievementService: service,
      characterService: CharacterService(dio: dio),
      itemService: ItemService(dio: dio),
    );
  });

  tearDown(() => dio.close());

  testWidgets(
    'daily tab labels remain readable in both themes and selections',
    (tester) async {
      final bloc = AchievementBloc(achievementRepository: repository);
      addTearDown(bloc.close);
      final loaded = bloc.stream.firstWhere(
        (state) =>
            state is LoadedAchievementsState &&
            state.achievementStatus == ProgressionDataStatus.available,
      );
      bloc.add(LoadAchievementsEvent(includeProgress: false));
      await loaded;

      for (final theme in [lightTheme, darkTheme]) {
        for (final category in ['PvE', 'PvP', 'WvW', 'Fractals', 'Other']) {
          await tester.pumpWidget(
            BlocProvider.value(
              value: bloc,
              child: MaterialApp(
                theme: theme,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.5)),
                  child: child!,
                ),
                home: DailiesPage(category),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final tabBar = find.byType(TabBar);
          final background = tester
              .widget<Material>(
                find
                    .ancestor(of: tabBar, matching: find.byType(Material))
                    .first,
              )
              .color!;

          TextStyle expectReadable(String label) {
            final richText = tester.widget<RichText>(
              find.descendant(
                of: find.text(label),
                matching: find.byType(RichText),
              ),
            );
            final color = richText.text.style!.color!;
            final foreground = Color.alphaBlend(color, background);
            final lighter =
                foreground.computeLuminance() > background.computeLuminance()
                ? foreground.computeLuminance()
                : background.computeLuminance();
            final darker =
                foreground.computeLuminance() < background.computeLuminance()
                ? foreground.computeLuminance()
                : background.computeLuminance();
            expect(
              (lighter + 0.05) / (darker + 0.05),
              greaterThanOrEqualTo(4.5),
              reason: '$category ${theme.brightness}: $label',
            );
            return richText.text.style!;
          }

          expect(
            expectReadable('Today').fontWeight!.value,
            greaterThan(expectReadable('Tomorrow').fontWeight!.value),
          );
          await tester.tap(find.text('Tomorrow'));
          await tester.pumpAndSettle();
          expect(DefaultTabController.of(tester.element(tabBar)).index, 1);
          expect(
            expectReadable('Tomorrow').fontWeight!.value,
            greaterThan(expectReadable('Today').fontWeight!.value),
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }
    },
  );

  test(
    'achievement title metadata fails independently and refreshes on retry',
    () async {
      var status = 200;
      Object body = <Object>[];
      var requests = 0;
      DioExceptionType? failure;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests++;
            if (failure != null) {
              handler.reject(
                DioException(requestOptions: options, type: failure),
              );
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
      final achievement = Achievement(
        id: 1,
        name: 'Achievement',
        description: 'Preserved details',
        rewards: [AchievementRewards(type: 'Title', id: 653)],
      );
      final noTitle = Achievement(id: 2, name: 'No title');
      await repository.loadAchievementDetails(noTitle, [noTitle]);
      expect(requests, 0);

      status = 503;
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.loaded, isTrue);
      expect(achievement.titleDetailsIncomplete, isTrue);
      expect(achievement.description, 'Preserved details');
      expect(achievement.rewards.single.title, isNull);

      status = 200;
      body = <Object>[];
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.titleDetailsIncomplete, isTrue);

      body = [
        {'id': 653, 'name': 'Monument Seeker'},
      ];
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.titleDetailsIncomplete, isFalse);
      expect(achievement.rewards.single.title!.name, 'Monument Seeker');
      expect(requests, 3);

      achievement.titleDetailsIncomplete = true;
      status = 206;
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.titleDetailsIncomplete, isTrue);
      expect(achievement.rewards.single.title, isNull);
      status = 200;
      body = [
        {'id': 653, 'name': 'First'},
        {'id': 653, 'name': 'Duplicate'},
        {'id': 1, 'name': 'Available'},
      ];
      achievement.rewards.add(AchievementRewards(type: 'Title', id: 1));
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.titleDetailsIncomplete, isTrue);
      expect(achievement.rewards.first.title, isNull);
      expect(achievement.rewards.last.title!.name, 'Available');
      achievement.rewards.removeLast();
      body = [
        {'id': 653, 'name': ''},
      ];
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.titleDetailsIncomplete, isTrue);
      expect(achievement.rewards.single.title, isNull);

      body = [
        {'id': 653, 'name': 7},
      ];
      await repository.loadAchievementDetails(achievement, [achievement]);
      expect(achievement.titleDetailsIncomplete, isTrue);

      failure = DioExceptionType.cancel;
      await expectLater(
        repository.loadAchievementDetails(achievement, [achievement]),
        throwsA(isA<DioException>()),
      );
    },
  );

  test(
    'daily failures are independent and do not block achievements',
    () async {
      service.failToday = true;
      var data = await repository.getAchievements(false);
      expect(
        data.achievementGroups.single.categoriesInfo.single.name,
        'Category',
      );
      expect(data.dailies, isNull);
      expect(data.dailiesTomorrow!.pve.single.achievementInfo!.id, 2);

      service.failToday = false;
      service.failTomorrow = true;
      data = await repository.getAchievements(false);
      expect(data.dailies!.pve.single.achievementInfo!.id, 2);
      expect(data.dailiesTomorrow, isNull);

      service.failToday = true;
      data = await repository.getAchievements(false);
      expect(data.dailies, isNull);
      expect(data.dailiesTomorrow, isNull);
      expect(data.achievements.single.id, 1);
    },
  );

  test('general achievement errors still propagate', () async {
    service.failGroups = true;
    await expectLater(repository.getAchievements(false), throwsStateError);
  });

  test(
    'catalog HTTP errors are surfaced even when Dio accepts the status',
    () async {
      final adapter = _HttpAdapter()..statusCode = 404;
      dio.httpClientAdapter = adapter;
      dio.options.validateStatus = (_) => true;
      final api = AchievementService(dio: dio);
      await expectLater(
        api.getAchievementGroups(),
        throwsA(isA<DioException>()),
      );
      await expectLater(
        api.getAchievementCategories(),
        throwsA(isA<DioException>()),
      );
    },
  );

  test(
    'catalog outages leave daily and fractal data usable and recover',
    () async {
      service.fractals = FractalDailies(
        today: [Daily(id: 3, requiredAccess: [])],
        tomorrow: [Daily(id: 4, requiredAccess: [])],
      );
      final outage = DioException(
        requestOptions: RequestOptions(path: '/groups'),
      );
      for (final broken in ['groups', 'categories', 'both']) {
        service.groupsError = broken != 'categories' ? outage : null;
        service.categoriesError = broken != 'groups'
            ? const FormatException('invalid categories')
            : null;
        final data = await repository.getAchievements(true);
        expect(data.groupsUnavailable, broken != 'categories');
        expect(data.categoriesUnavailable, broken != 'groups');
        expect(data.achievementPoints, isNull);
        expect(data.dailies!.pve.single.achievementInfo!.id, 2);
        expect(data.fractalDailies!.today!.single.achievementInfo!.id, 3);
        expect(data.fractalDailies!.tomorrow!.single.achievementInfo!.id, 4);
        if (broken == 'categories') {
          expect(data.achievementGroups.single.unavailableCategoryIds, [1]);
        }
      }
      service.groupsError = null;
      service.categoriesError = null;
      final recovered = await repository.getAchievements(true);
      expect(recovered.groupsUnavailable, isFalse);
      expect(recovered.categoriesUnavailable, isFalse);
      expect(recovered.achievementGroups.single.categoriesInfo.single.id, 1);
      expect(recovered.achievementPoints, isNotNull);
    },
  );

  test(
    'Hall of Monuments categories associate account progress and isolate outages',
    () async {
      service.groupsOverride = AchievementCatalog(
        entries: [
          AchievementGroup(
            id: 'monuments',
            name: 'Hall of Monuments',
            description: '',
            order: 0,
            categories: [50],
          ),
        ],
      );
      service.categoriesOverride = AchievementCatalog(
        entries: [
          AchievementCategory(
            id: 50,
            name: 'Monuments',
            description: '',
            order: 0,
            icon: '',
            achievements: [9639, 9640],
          ),
        ],
      );
      service.progressOverride = [AchievementProgress(id: 9639, done: true)];
      var data = await repository.getAchievements(true);
      var category = data.achievementGroups.single.categoriesInfo.single;
      expect(category.achievementsInfo.map((entry) => entry.id), [9639, 9640]);
      expect(category.achievementsInfo.first.progress?.done, isTrue);
      expect(category.completedAchievements, 1);
      service.progressError = DioException(
        requestOptions: RequestOptions(path: '/account/achievements'),
      );
      data = await repository.getAchievements(true);
      category = data.achievementGroups.single.categoriesInfo.single;
      expect(data.progressUnavailable, isTrue);
      expect(category.completedAchievements, isNull);
      expect(category.achievementsInfo, hasLength(2));
    },
  );

  test(
    'account progress failures preserve definitions and recover without fake totals',
    () async {
      service.progressError = DioException(
        requestOptions: RequestOptions(path: '/account/achievements'),
      );
      var data = await repository.getAchievements(true);
      final category = data.achievementGroups.single.categoriesInfo.single;
      expect(data.progressUnavailable, isTrue);
      expect(data.achievements.first.progress, isNull);
      expect(category.completedAchievements, isNull);
      expect(data.achievementPoints, isNull);
      expect(data.dailies, isNotNull);
      service.progressError = const FormatException('bad progress');
      expect(
        (await repository.getAchievements(true)).progressUnavailable,
        isTrue,
      );
      service.progressError = null;
      data = await repository.getAchievements(true);
      expect(data.progressUnavailable, isFalse);
      expect(
        data
            .achievementGroups
            .single
            .categoriesInfo
            .single
            .completedAchievements,
        1,
      );
      expect(data.achievementPoints, isNotNull);
      final calls = service.progressCalls;
      data = await repository.getAchievements(false);
      expect(service.progressCalls, calls);
      expect(data.progressUnavailable, isFalse);
      expect(
        data
            .achievementGroups
            .single
            .categoriesInfo
            .single
            .completedAchievements,
        isNull,
      );
    },
  );

  test('account progress starts alongside the catalog requests', () async {
    final pending = Completer<void>();
    service.pendingGroups = pending;
    final load = repository.getAchievements(true);
    await Future<void>.delayed(Duration.zero);
    expect(service.progressCalls, 1);
    pending.complete();
    await load;
  });

  test('progress API validates the whole response and nested bits', () async {
    final adapter = _HttpAdapter()..statusCode = 200;
    dio.httpClientAdapter = adapter;
    final api = AchievementService(dio: dio);
    adapter.body = '[]';
    expect(await api.getAchievementProgress(), isEmpty);
    adapter.body = '{}';
    await expectLater(api.getAchievementProgress(), throwsFormatException);
    adapter.body = '[null]';
    await expectLater(api.getAchievementProgress(), throwsA(isA<TypeError>()));
    adapter.body = jsonEncode([
      {
        'id': 1,
        'done': true,
        'bits': [1, 'bad'],
      },
    ]);
    await expectLater(api.getAchievementProgress(), throwsA(isA<TypeError>()));
    adapter.statusCode = 206;
    adapter.body = '[]';
    await expectLater(
      api.getAchievementProgress(),
      throwsA(isA<DioException>()),
    );
  });

  test(
    'missing definitions and categories remain isolated and recover',
    () async {
      service.missingAchievementIds.add(5);
      service.missingCategory = true;
      final partial = await repository.getAchievements(true);
      final group = partial.achievementGroups.single;
      final category = group.categoriesInfo.single;
      expect(group.unavailableCategoryIds, [99]);
      expect(category.unavailableAchievementIds, [5]);
      expect(category.achievementsInfo.map((entry) => entry.id), [1]);
      expect(category.completedAchievements, isNull);
      expect(partial.achievementPoints, isNull);
      expect(partial.definitionsIncomplete, isTrue);
      expect(partial.dailies, isNotNull);

      service.missingAchievementIds.clear();
      service.missingCategory = false;
      final recovered = await repository.getAchievements(true);
      expect(
        recovered.achievementGroups.single.unavailableCategoryIds,
        isEmpty,
      );
      expect(
        recovered
            .achievementGroups
            .single
            .categoriesInfo
            .single
            .unavailableAchievementIds,
        isEmpty,
      );
      expect(recovered.achievementPoints, isNotNull);
      expect(recovered.definitionsIncomplete, isFalse);
    },
  );

  test(
    'incomplete catalogs suppress totals even without referenced IDs',
    () async {
      service.incompleteGroups = true;
      var data = await repository.getAchievements(true);
      expect(data.incompleteCatalog, isTrue);
      expect(data.achievementGroups.single.name, 'Group');
      expect(data.achievementPoints, isNull);
      service.incompleteGroups = false;
      service.incompleteCategories = true;
      data = await repository.getAchievements(true);
      expect(data.incompleteCatalog, isTrue);
      expect(data.achievementPoints, isNull);
      service.incompleteCategories = false;
      data = await repository.getAchievements(true);
      expect(data.incompleteCatalog, isFalse);
      expect(data.achievementPoints, isNotNull);
    },
  );

  test(
    'catalog parsing isolates malformed records and validates nested IDs',
    () async {
      final adapter = _HttpAdapter()..statusCode = 200;
      dio.httpClientAdapter = adapter;
      final api = AchievementService(dio: dio);
      final group = {
        'id': 'group',
        'name': 'Group',
        'description': '',
        'order': 0,
        'categories': [1, 2],
        'future_field': true,
      };
      adapter.body = jsonEncode([
        group,
        {
          ...group,
          'id': 'broken',
          'categories': [1, 'bad'],
        },
        null,
      ]);
      final groups = await api.getAchievementGroups();
      expect(groups.entries.map((entry) => entry.id), ['group']);
      expect(groups.incomplete, isTrue);

      final category = {
        'id': 1,
        'name': 'Category',
        'description': '',
        'order': 0,
        'icon': '',
        'achievements': [7],
      };
      adapter.body = jsonEncode([
        category,
        {
          ...category,
          'id': 2,
          'achievements': [8, 'bad'],
        },
        {'id': 3},
      ]);
      final categories = await api.getAchievementCategories();
      expect(categories.entries.map((entry) => entry.id), [1]);
      expect(categories.incomplete, isTrue);
      service
        ..groupsOverride = groups
        ..categoriesOverride = categories;
      final partial = await repository.getAchievements(true);
      expect(partial.achievementGroups.single.categoriesInfo.single.id, 1);
      expect(partial.achievementGroups.single.unavailableCategoryIds, [2]);
      expect(partial.incompleteCatalog, isTrue);
      expect(partial.achievementPoints, isNull);
      adapter.body = '[]';
      expect((await api.getAchievementGroups()).incomplete, isFalse);
      adapter.statusCode = 206;
      adapter.body = jsonEncode([group]);
      final partialResponse = await api.getAchievementGroups();
      expect(partialResponse.entries.single.id, 'group');
      expect(partialResponse.incomplete, isTrue);
      adapter.body = jsonEncode([category]);
      final partialCategories = await api.getAchievementCategories();
      expect(partialCategories.entries.single.id, 1);
      expect(partialCategories.incomplete, isTrue);
      adapter.statusCode = 200;
      adapter.body = '{}';
      await expectLater(api.getAchievementCategories(), throwsFormatException);
    },
  );

  test('malformed legacy dailies do not block general achievements', () async {
    service.todayError = const FormatException('Invalid legacy daily response');
    final data = await repository.getAchievements(false);
    expect(data.dailies, isNull);
    expect(data.dailiesTomorrow!.pve.single.achievementInfo!.id, 2);
    expect(
      data.achievementGroups.single.categoriesInfo.single.name,
      'Category',
    );
    service.todayError = null;
    expect((await repository.getAchievements(false)).dailies, isNotNull);
  });

  test(
    'daily service distinguishes malformed payloads from explicit empty lists',
    () async {
      final adapter = _HttpAdapter()..statusCode = 200;
      dio.options.baseUrl = 'https://example.test';
      dio.httpClientAdapter = adapter;
      final actualService = AchievementService(dio: dio);
      for (final body in <Object?>[
        null,
        [],
        {},
        {'text': 'Unavailable'},
        {'pve': null},
        {'pve': {}},
        {
          'pve': [1],
        },
        {
          'pve': [
            {'id': '2', 'required_access': []},
          ],
        },
        {
          'pve': [
            {
              'id': 2,
              'required_access': [1],
            },
          ],
        },
        {
          'pve': [
            {
              'id': 2,
              'required_access': [],
              'level': {'min': 1},
            },
          ],
        },
      ]) {
        adapter.body = jsonEncode(body);
        await expectLater(actualService.getDailies(), throwsFormatException);
      }
      adapter.body = jsonEncode({'pve': [], 'pvp': [], 'wvw': []});
      expect((await actualService.getDailies()).pve, isEmpty);
      adapter.body = jsonEncode({
        'pve': [
          {
            'id': 2,
            'required_access': ['GuildWars2'],
            'level': {'min': 1, 'max': 80},
          },
        ],
      });
      final daily = (await actualService.getDailies()).pve.single;
      expect(daily.id, 2);
      expect(daily.requiredAccess, ['GuildWars2']);
      expect(daily.level!.max, 80);
    },
  );

  test('fractal categories use the modern schema and validate lists', () async {
    final adapter = _HttpAdapter()
      ..statusCode = 200
      ..body = jsonEncode({
        'achievements': [
          {'id': 3},
        ],
        'tomorrow': [
          {'id': 4},
        ],
      });
    dio.options.baseUrl = 'https://example.test';
    dio.httpClientAdapter = adapter;
    final actualService = AchievementService(dio: dio);

    final result = await actualService.getFractalDailies();
    expect(adapter.request!.path, '/achievements/categories/88');
    expect(
      adapter.request!.headers['X-Schema-Version'],
      '2022-03-23T19:00:00.000Z',
    );
    expect(result.today!.single.id, 3);
    expect(result.tomorrow!.single.id, 4);

    adapter.body = jsonEncode({
      'achievements': [
        {'id': 3},
      ],
    });
    expect((await actualService.getFractalDailies()).tomorrow, isNull);
    adapter.body = jsonEncode({
      'achievements': [3],
    });
    await expectLater(actualService.getFractalDailies(), throwsFormatException);
    adapter.statusCode = 503;
    await expectLater(
      actualService.getFractalDailies(),
      throwsA(isA<DioException>()),
    );
  });

  test('fractal lists remain independent of legacy daily failures', () async {
    service.failToday = true;
    service.failTomorrow = true;
    service.fractals = FractalDailies(
      today: [Daily(id: 3, requiredAccess: [])],
      tomorrow: [Daily(id: 4, requiredAccess: [])],
    );
    final data = await repository.getAchievements(false);
    expect(data.dailies, isNull);
    expect(data.fractalDailies!.today!.single.achievementInfo!.id, 3);
    expect(data.fractalDailies!.tomorrow!.single.achievementInfo!.id, 4);

    service.failFractals = true;
    final unavailable = await repository.getAchievements(false);
    expect(unavailable.fractalDailies, isNull);
    expect(unavailable.achievementGroups, isNotEmpty);
  });

  test(
    'daily service reports non-success responses as request failures',
    () async {
      final adapter = _HttpAdapter();
      dio.httpClientAdapter = adapter;
      dio.options.baseUrl = 'https://example.test';
      dio.options.validateStatus = (status) => status != null && status < 500;
      final actualService = AchievementService(dio: dio);

      for (final status in [404, 503]) {
        adapter.statusCode = status;
        await expectLater(
          actualService.getDailies(),
          throwsA(
            isA<DioException>().having(
              (error) => error.response?.statusCode,
              'status',
              status,
            ),
          ),
        );
      }
    },
  );

  testWidgets('unavailable daily tab offers retry and recovers', (
    tester,
  ) async {
    service.failToday = true;
    final bloc = AchievementBloc(achievementRepository: repository);
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (s) =>
          s is LoadedAchievementsState &&
          s.achievementStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: false));
    await loaded;

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: bloc, child: DailiesPage('PvE')),
      ),
    );
    expect(
      find.text('Legacy daily data for today is unavailable.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);

    service.failToday = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(
      find.text('Legacy daily data for today is unavailable.'),
      findsNothing,
    );
    expect(find.text('Achievement 2'), findsOneWidget);
  });

  testWidgets('daily data remains usable during a progress outage', (
    tester,
  ) async {
    service.progressError = DioException(
      requestOptions: RequestOptions(path: '/account/achievements'),
    );
    final bloc = AchievementBloc(achievementRepository: repository);
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (s) =>
          s is LoadedAchievementsState &&
          s.achievementStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await loaded;
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(home: DailiesPage('PvE')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Achievement progress is unavailable.'), findsOneWidget);
    expect(find.text('Achievement 2'), findsOneWidget);
    service.progressError = null;
    await tester.tap(find.text('Retry loading achievements'));
    await tester.pumpAndSettle();
    expect(find.text('Achievement progress is unavailable.'), findsNothing);
    expect((bloc.state as LoadedAchievementsState).includesProgress, isTrue);
    expect(service.progressCalls, 2);
  });

  testWidgets('missing daily definitions show retry and recover', (
    tester,
  ) async {
    service.missingAchievementIds.add(2);
    final bloc = AchievementBloc(achievementRepository: repository);
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (s) =>
          s is LoadedAchievementsState &&
          s.achievementStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await loaded;
    expect((bloc.state as LoadedAchievementsState).achievementPoints, isNull);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(home: DailiesPage('PvE')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Achievement 2 unavailable'), findsOneWidget);
    expect(
      find.text('Some daily achievement details are unavailable.'),
      findsOneWidget,
    );
    service.missingAchievementIds.clear();
    await tester.tap(find.text('Retry loading achievements'));
    await tester.pumpAndSettle();
    expect(find.text('Achievement 2'), findsOneWidget);
    expect(
      find.text('Some daily achievement details are unavailable.'),
      findsNothing,
    );
    expect((bloc.state as LoadedAchievementsState).includesProgress, isTrue);
  });

  testWidgets('favorites warn about missing definitions and recover', (
    tester,
  ) async {
    service.categoriesOverride = AchievementCatalog(
      entries: [
        AchievementCategory(
          id: 1,
          name: 'Category',
          description: '',
          order: 0,
          icon: '',
          achievements: [1, 5],
        ),
      ],
    );
    service.missingAchievementIds.add(5);
    service.favoriteIds.addAll([1, 5]);
    final bloc = AchievementBloc(achievementRepository: repository);
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (s) =>
          s is LoadedAchievementsState &&
          s.achievementStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: false));
    await loaded;
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: _localizedApp(FavoriteAchievementsPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Achievement 1'), findsOneWidget);
    expect(
      find.text(
        'Some favorites may be unavailable because achievement definitions could not be loaded.',
      ),
      findsOneWidget,
    );
    service.missingAchievementIds.clear();
    await tester.tap(find.text('Retry loading achievements'));
    await tester.pumpAndSettle();
    expect(find.text('Achievement 5'), findsOneWidget);
    expect(
      find.text(
        'Some favorites may be unavailable because achievement definitions could not be loaded.',
      ),
      findsNothing,
    );
    expect((bloc.state as LoadedAchievementsState).includesProgress, isFalse);
  });

  testWidgets(
    'catalog outage shows a retry while daily achievements remain usable',
    (tester) async {
      service.groupsError = DioException(
        requestOptions: RequestOptions(path: '/groups'),
      );
      service.categoriesError = const FormatException('invalid categories');
      final bloc = AchievementBloc(achievementRepository: repository);
      addTearDown(bloc.close);
      final loaded = bloc.stream.firstWhere(
        (s) =>
            s is LoadedAchievementsState &&
            s.achievementStatus == ProgressionDataStatus.available &&
            s.masteryStatus == ProgressionDataStatus.available,
      );
      bloc.add(LoadAchievementsEvent(includeProgress: true));
      await loaded;
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(home: DailiesPage('PvE')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Achievement 2'), findsOneWidget);
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: _localizedApp(AchievementCategoriesPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Achievement groups are unavailable.'), findsOneWidget);
      expect(
        find.text('Achievement categories are unavailable.'),
        findsOneWidget,
      );
      service.groupsError = null;
      service.categoriesError = null;
      await tester.tap(find.text('Retry loading achievements').first);
      await tester.pumpAndSettle();
      expect(find.text('Group'), findsOneWidget);
      expect(find.text('Achievement groups are unavailable.'), findsNothing);
      expect((bloc.state as LoadedAchievementsState).includesProgress, isTrue);
    },
  );

  testWidgets('favorites warn about an incomplete list during category outage', (
    tester,
  ) async {
    service.categoriesError = const FormatException('invalid categories');
    service.favoriteIds.addAll([2, 99]);
    final bloc = AchievementBloc(achievementRepository: repository);
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (s) =>
          s is LoadedAchievementsState &&
          s.achievementStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await loaded;
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: _localizedApp(FavoriteAchievementsPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Achievement 2'), findsOneWidget);
    expect(
      find.text(
        'Some favorites may be unavailable because achievement categories could not be loaded.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('fractal tabs show separate lists without account completion', (
    tester,
  ) async {
    service.failToday = true;
    service.failTomorrow = true;
    service.detailsLoaded = true;
    service.fractals = FractalDailies(
      today: [Daily(id: 3, requiredAccess: [])],
      tomorrow: [Daily(id: 4, requiredAccess: [])],
    );
    SharedPreferences.setMockInitialValues({});
    final configService = ConfigurationService();
    await configService.loadConfiguration();
    final configBloc = ConfigurationBloc(
      configurationRepository: ConfigurationRepository(
        configurationService: configService,
      ),
    );
    addTearDown(configBloc.close);
    final bloc = AchievementBloc(achievementRepository: repository);
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (s) =>
          s is LoadedAchievementsState &&
          s.achievementStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: true));
    await loaded;

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider.value(value: configBloc),
        ],
        child: MaterialApp(home: DailiesPage('Fractals')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Achievement 3'), findsOneWidget);
    expect(find.text('Completion status is not shown.'), findsOneWidget);
    expect(
      tester
          .widget<AchievementButton>(find.byType(AchievementButton))
          .includeProgression,
      isFalse,
    );

    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    expect(find.text('Achievement 4'), findsOneWidget);
    expect(
      tester
          .widget<AchievementButton>(find.byType(AchievementButton))
          .includeProgression,
      isFalse,
    );
    await tester.tap(find.text('Achievement 4'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 0'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    service.fractals = FractalDailies(
      today: [Daily(id: 5, requiredAccess: [])],
      tomorrow: [Daily(id: 6, requiredAccess: [])],
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Achievement 6'), findsOneWidget);
    expect(find.text('Achievement 4'), findsNothing);
    service.fractals = FractalDailies(
      today: [Daily(id: 7, requiredAccess: [])],
      tomorrow: [Daily(id: 8, requiredAccess: [])],
    );
    final now = DateTime.now().toUtc();
    final nextReset = DateTime.utc(now.year, now.month, now.day + 1);
    await tester.pump(nextReset.difference(now) + const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Achievement 8'), findsOneWidget);
    expect(find.text('Achievement 6'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('fractal outage has retry without blocking other achievements', (
    tester,
  ) async {
    service.failFractals = true;
    final bloc = AchievementBloc(achievementRepository: repository);
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (s) =>
          s is LoadedAchievementsState &&
          s.achievementStatus == ProgressionDataStatus.available,
    );
    bloc.add(LoadAchievementsEvent(includeProgress: false));
    await loaded;
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(home: DailiesPage('Fractals')),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Fractal daily data for today is unavailable.'),
      findsOneWidget,
    );
    service.failFractals = false;
    service.fractals = FractalDailies(
      today: [Daily(id: 3, requiredAccess: [])],
      tomorrow: null,
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Achievement 3'), findsOneWidget);
    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    expect(
      find.text('Fractal daily data for tomorrow is unavailable.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('blank collection details are displayed as unavailable', (
    tester,
  ) async {
    final achievement = Achievement.fromJson({
      'id': 3,
      'name': 'Collection',
      'bits': [<String, dynamic>{}],
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AchievementBitsCard(
            achievement: achievement,
            includeProgression: false,
          ),
        ),
      ),
    );
    expect(find.text('Objective unavailable'), findsOneWidget);
  });

  testWidgets('missing mini collection details identify the mini', (
    tester,
  ) async {
    final achievement = Achievement.fromJson({
      'id': 3,
      'name': 'Collection',
      'bits': [
        {'type': 'Minipet', 'id': 42},
      ],
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AchievementBitsCard(
            achievement: achievement,
            includeProgression: false,
          ),
        ),
      ),
    );
    expect(find.text('Mini unavailable'), findsOneWidget);
  });
}

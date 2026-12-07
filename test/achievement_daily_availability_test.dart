import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_category.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_group.dart';
import 'package:guildwars2_companion/features/achievement/models/daily.dart';
import 'package:guildwars2_companion/features/achievement/pages/dailies.dart';
import 'package:guildwars2_companion/features/achievement/repositories/achievement.dart';
import 'package:guildwars2_companion/features/achievement/services/achievement.dart';
import 'package:guildwars2_companion/features/achievement/widgets/bits_card.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery.dart';
import 'package:material_ui/material_ui.dart';

class _HttpAdapter implements HttpClientAdapter {
  int statusCode = 404;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString('{}', statusCode);

  @override
  void close({bool force = false}) {}
}

class _AchievementService extends AchievementService {
  _AchievementService(Dio dio) : super(dio: dio);

  bool failToday = false;
  bool failTomorrow = false;
  bool failGroups = false;

  @override
  Future<void> loadCachedData() async {}

  @override
  Future<List<AchievementGroup>> getAchievementGroups() async {
    if (failGroups) throw StateError('groups unavailable');
    return [
      AchievementGroup(
        id: 'group',
        name: 'Group',
        description: '',
        order: 0,
        categories: [1],
      ),
    ];
  }

  @override
  Future<List<AchievementCategory>> getAchievementCategories() async => [
    AchievementCategory(
      id: 1,
      name: 'Category',
      description: '',
      order: 0,
      icon: '',
      achievements: [1],
    ),
  ];

  @override
  Future<DailyGroup> getDailies({bool tomorrow = false}) async {
    if (tomorrow ? failTomorrow : failToday) {
      throw DioException(requestOptions: RequestOptions(path: '/daily'));
    }
    return DailyGroup(pve: [Daily(id: 2, requiredAccess: [])]);
  }

  @override
  Future<List<Achievement>> getAchievements(List<int> ids) async =>
      ids.map((id) => Achievement(id: id, name: 'Achievement $id')).toList();

  @override
  Future<List<int>> getFavoriteAchievements() async => [];

  @override
  Future<List<Mastery>> getMasteries() async => [];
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
    final loaded = bloc.stream.where((s) => s is LoadedAchievementsState).first;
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
}

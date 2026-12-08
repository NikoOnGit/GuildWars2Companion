import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/utils/guild_wars_icons.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/repositories/achievement.dart';
import 'package:guildwars2_companion/features/achievement/services/achievement.dart';
import 'package:guildwars2_companion/features/achievement/widgets/rewards_card.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery_progress.dart';
import 'package:guildwars2_companion/features/mastery/pages/masteries.dart';
import 'package:guildwars2_companion/features/mastery/widgets/icon.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> _track(
  int id,
  String name,
  String region, {
  int order = 1,
}) => {
  'id': id,
  'name': name,
  'region': region,
  'order': order,
  'requirement': '',
  'background': '',
  'levels': [
    {
      'name': 'Level',
      'description': '',
      'instruction': '',
      'icon': 'https://example.invalid/icon.png',
      'point_cost': 2,
      'exp_cost': 381000,
    },
  ],
};

class _MasteryService extends AchievementService {
  _MasteryService(Dio dio) : super(dio: dio);

  int progressCalls = 0;
  List<MasteryProgress>? progress = [
    MasteryProgress(id: 40, level: 0),
    MasteryProgress(id: 29),
  ];

  @override
  Future<List<Mastery>> getMasteries() async => [
    _track(9001, 'Future track', 'FutureRegion', order: 0),
    _track(45, 'Castoran Survivalist', 'Magic'),
    _track(40, 'Homesteading', 'Wild', order: 3),
    _track(29, 'Skiff Piloting', 'Jade'),
    _track(4, 'Pact Commander', 'Tyria'),
    _track(22, 'Resilience Essence Manipulation', 'Tundra'),
    _track(36, 'Flight Training', 'Sky'),
    _track(42, 'Lowland Kodan', 'Wild', order: 1),
  ].map(Mastery.fromJson).toList();

  @override
  Future<List<MasteryProgress>?> getMasteryProgress() async {
    progressCalls++;
    return progress;
  }
}

class _LoadedMasteriesBloc extends AchievementBloc {
  _LoadedMasteriesBloc({
    required super.achievementRepository,
    required List<Mastery> masteries,
  }) {
    emit(
      LoadedAchievementsState(
        achievementGroups: [],
        dailies: null,
        dailiesTomorrow: null,
        fractalDailies: null,
        achievements: [],
        favoriteAchievements: [],
        masteries: masteries,
        includesProgress: false,
        achievementPoints: 0,
        masteryLevel: null,
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'new mastery regions remain distinct and readable in both themes',
    (tester) async {
      final dio = Dio();
      addTearDown(dio.close);
      final bloc = _LoadedMasteriesBloc(
        achievementRepository: AchievementRepository(
          achievementService: _MasteryService(dio),
          characterService: CharacterService(dio: dio),
          itemService: ItemService(dio: dio),
        ),
        masteries: [
          Mastery.fromJson(_track(36, 'Flight Training', 'Sky')),
          Mastery.fromJson(_track(40, 'Homesteading', 'Wild')),
          Mastery.fromJson(_track(45, 'Castoran Survivalist', 'Magic')),
        ],
      );
      addTearDown(bloc.close);
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          BlocProvider<AchievementBloc>.value(
            value: bloc,
            child: MaterialApp(
              theme: ThemeData(brightness: brightness),
              home: MasteriesPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final cards = tester.widgetList<CompanionButton>(
          find.byType(CompanionButton),
        );
        expect(cards.map((c) => c.color).toSet(), hasLength(3));
        expect(
          cards.every(
            (c) => c.color != GuildWarsUtil.regionColor('FutureRegion'),
          ),
          isTrue,
        );
        for (final card in cards) {
          expect(
            1.05 / (card.color.computeLuminance() + 0.05),
            greaterThanOrEqualTo(4.5),
          );
        }
        if (brightness == Brightness.dark) {
          final symbols = tester.widgetList<Icon>(
            find.byIcon(GuildWarsIcons.mastery),
          );
          expect(symbols.map((i) => i.color).toSet(), hasLength(3));
          for (final symbol in symbols) {
            expect(symbol.color, isNot(Colors.white));
            expect(
              (symbol.color!.computeLuminance() + 0.05) /
                  (const Color(0xFF323232).computeLuminance() + 0.05),
              greaterThanOrEqualTo(3),
            );
          }
        }
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test(
    'groups current API regions without mixing track orders or inventing progress',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _MasteryService(dio);
      final repository = AchievementRepository(
        achievementService: service,
        characterService: CharacterService(dio: dio),
        itemService: ItemService(dio: dio),
      );
      final data = await repository.getMasteries(true);
      expect(data.masteries.map((m) => m.id), [
        4,
        22,
        29,
        36,
        42,
        40,
        45,
        9001,
      ]);
      expect(data.masteryLevel, 2);
      expect(
        data.masteries.singleWhere((m) => m.id == 40).levels.single.done,
        isTrue,
      );
      expect(data.masteries.singleWhere((m) => m.id == 29).level, 0);
      expect(data.masteries.singleWhere((m) => m.id == 36).level, 0);
      final withoutProgress = await repository.getMasteries(false);
      expect(withoutProgress.masteryLevel, isNull);
      expect(
        withoutProgress.masteries.every(
          (m) => m.level == null && !m.levels.single.done,
        ),
        isTrue,
      );
      expect(service.progressCalls, 1);
      service.progress = null;
      expect((await repository.getMasteries(true)).masteryLevel, isNull);
      service.progress = [MasteryProgress(id: 40, level: 1)];
      await expectLater(repository.getMasteries(true), throwsStateError);
    },
  );

  test('preserves modern mastery API names and icons through parsing', () {
    // Reduced public /v2/masteries/36 sample; only the first level is needed.
    final json = _track(36, 'Flight Training', 'Sky');
    final level = (json['levels'] as List).single as Map<String, dynamic>;
    level['name'] = 'Who Rescues Whom?';
    level['icon'] =
        'https://render.guildwars2.com/file/4568B0C768A80FBFC49BF663300BE3F3D96AF979/3124889.png';
    final mastery = Mastery.fromJson(json);
    expect(mastery.name, 'Flight Training');
    expect(mastery.levels.single.name, 'Who Rescues Whom?');
    expect(mastery.toJson(), json);
    expect(MasteryProgress.fromJson({'id': 29}).toJson(), {'id': 29});
    expect(GuildWarsUtil.masteryName('Unknown'), 'Unknown');
    expect(GuildWarsUtil.masteryName('FutureRegion'), 'FutureRegion');
  });

  testWidgets(
    'mastery rewards name modern regions, wrap and use honest badge fallbacks',
    (tester) async {
      final achievement = Achievement(
        id: 1,
        name: 'Mastery rewards',
        rewards: ['Jade', 'Sky', 'Wild', 'Magic', 'FutureRegion', 'Unknown']
            .map(
              (region) => AchievementRewards(type: 'Mastery', region: region),
            )
            .toList(),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: 280,
                  child: AchievementRewardsCard(achievement: achievement),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final name in [
        'End of Dragons',
        'Secrets of the Obscure',
        'Janthir Wilds',
        'Visions of Eternity',
        'FutureRegion',
        'Unknown',
      ]) {
        expect(find.text('$name Mastery point'), findsOneWidget);
      }
      expect(find.byIcon(GuildWarsIcons.mastery), findsNWidgets(5));
      expect(
        find.byTooltip(
          'FutureRegion mastery point (regional icon unavailable)',
        ),
        findsOneWidget,
      );
      final image = tester.widget<Image>(find.byType(Image));
      expect(
        (image.image as AssetImage).assetName,
        Assets.progressionMasteryUnknown,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        const MaterialApp(home: MasteryIcon(region: 'Icebrood', size: 32)),
      );
      await tester.pumpAndSettle();
      expect(
        (tester.widget<Image>(find.byType(Image)).image as AssetImage)
            .assetName,
        Assets.progressionMasteryTundra,
      );
    },
  );

  test('mastery data starts without account progress and round trips', () {
    final mastery = Mastery.fromJson({
      'id': 1,
      'name': 'Exalted Lore',
      'requirement': 'Unlock the track',
      'order': 2,
      'background': 'https://example.invalid/background.png',
      'region': 'Maguuma',
      'levels': [
        {
          'name': 'Exalted Markings',
          'description': 'Description',
          'instruction': 'Instruction',
          'icon': 'https://example.invalid/icon.png',
          'point_cost': 1,
          'exp_cost': 508000,
        },
      ],
    });

    expect(mastery.level, isNull);
    expect(mastery.levels.single.done, isFalse);
    final copy = Mastery.fromJson(mastery.toJson());
    expect(copy.levels.single.pointCost, 1);
    expect(copy.levels.single.expCost, 508000);
    expect(MasteryProgress.fromJson({'id': 1, 'level': 0}).level, 0);
  });
}

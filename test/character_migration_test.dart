import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/core/widgets/info_box.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/models/token_info.dart';
import 'package:guildwars2_companion/features/character/pages/character.dart';
import 'package:guildwars2_companion/features/character/pages/build.dart';
import 'package:guildwars2_companion/features/character/pages/characters.dart';
import 'package:guildwars2_companion/features/character/pages/equipment.dart';
import 'package:guildwars2_companion/features/character/pages/equipment_selection.dart';
import 'package:guildwars2_companion/features/character/pages/build_selection.dart';
import 'package:guildwars2_companion/features/character/pages/inventory.dart';
import 'package:guildwars2_companion/features/item/widgets/item_box.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/models/specialization.dart';
import 'package:guildwars2_companion/features/build/repositories/build.dart';
import 'package:guildwars2_companion/features/build/services/build.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/models/crafting.dart';
import 'package:guildwars2_companion/features/character/models/bags.dart';
import 'package:guildwars2_companion/features/character/models/equipment.dart';
import 'package:guildwars2_companion/features/character/repositories/character.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/character/widgets/details_builder.dart';
import 'package:guildwars2_companion/features/character/widgets/birthday_card.dart';
import 'package:guildwars2_companion/features/character/widgets/crafting_card.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'support/account_fixture.dart';
import 'support/api_fixture.dart';

class _AccountBloc extends Fake implements AccountBloc {
  @override
  AccountState get state => AuthenticatedState(
    createTestAccount(),
    TokenInfo(permissions: ['account', 'characters', 'builds', 'inventories']),
  );

  @override
  Stream<AccountState> get stream => const Stream.empty();
}

Character makeCharacter({int itemId = 42}) => Character.fromJson({
  'name': 'Example',
  'race': 'Asura',
  'gender': 'Female',
  'profession': 'Guardian',
  'level': 80,
  'age': 100,
  'created': '2020-01-01T00:00:00Z',
  'deaths': 2,
  'build_tabs': [
    {'tab': 1, 'is_active': false, 'build': null},
  ],
  'equipment_tabs': [
    {
      'tab': 1,
      'is_active': true,
      'name': 'Gear',
      'equipment': [
        {
          'id': itemId,
          'slot': 'Helm',
          'upgrades': [7, null],
        },
      ],
    },
  ],
});

class _CharacterRepository extends CharacterRepository {
  _CharacterRepository(Dio dio)
    : super(
        characterService: CharacterService(dio: dio),
        itemService: _ItemService(dio),
      );
  final started = Completer<void>();
  final release = Completer<void>();
  Character character = makeCharacter();
  bool failDetails = false;
  int itemCalls = 0;
  Object? loadError;
  bool empty = false;

  @override
  Future<List<Character>> getCharacters() async {
    if (!started.isCompleted) started.complete();
    await release.future;
    final error = loadError;
    if (error != null) throw error;
    return empty ? [] : [character];
  }

  @override
  Future<void> getCharacterItems(List<Character> characters) async {
    itemCalls++;
    if (failDetails) throw StateError('Item lookup failed');
    await super.getCharacterItems(characters);
  }
}

class _BuildRepository extends BuildRepository {
  _BuildRepository(Dio dio) : super(buildService: BuildService(dio: dio));
  List<Build>? received;
  bool failDetails = false;
  bool incomplete = false;
  int calls = 0;

  @override
  Future<void> fillAvailableBuildInformation(List<Build> builds) =>
      fillBuildInformation(builds);

  @override
  Future<void> fillBuildInformation(
    List<Build> builds, {
    List<Specialization>? fetchedSpecializations,
  }) async {
    calls++;
    if (failDetails) throw StateError('Build lookup failed');
    received = builds;
    for (final build in builds) {
      build.metadataIncomplete = incomplete;
    }
  }
}

class _ItemService extends ItemService {
  _ItemService(Dio dio) : super(dio: dio);
  List<int> requestedItems = [];
  Set<int> missingItems = {};

  @override
  Future<List<Item>> getItems(List<int> ids) async {
    requestedItems = ids;
    return ids.map(item).toList();
  }

  @override
  Future<List<Skin>> getSkins(List<int> ids) async => [];

  @override
  Future<List<Item>> getAvailableItems(
    List<int> ids, {
    required void Function(Object, StackTrace) onFailure,
  }) async {
    requestedItems = ids;
    return ids.where((id) => !missingItems.contains(id)).map(item).toList();
  }

  @override
  Future<List<Skin>> getAvailableSkins(
    List<int> ids, {
    required void Function(Object, StackTrace) onFailure,
  }) async => [];
}

Item item(int id) => Item.fromJson({
  'id': id,
  'name': 'Item $id',
  'type': 'Consumable',
  'level': 0,
  'rarity': 'Basic',
  'vendor_value': 1,
});

void main() {
  test('birthdays use 365-day intervals and retain today after gift time', () {
    const created = '2020-01-01T12:00:00Z';
    final before = nextCharacterBirthday(created, DateTime.utc(2020, 12, 30));
    expect(before?.number, 1);
    expect(before?.date.toUtc(), DateTime.utc(2020, 12, 31, 12));

    final today = nextCharacterBirthday(
      created,
      DateTime.utc(2020, 12, 31, 13),
    );
    expect(today?.number, 1);
    expect(today?.days, 0);

    final next = nextCharacterBirthday(created, DateTime.utc(2021, 1, 2));
    expect(next?.number, 2);
    expect(next?.date.toUtc(), DateTime.utc(2021, 12, 31, 12));
    expect(nextCharacterBirthday('invalid', DateTime.now()), isNull);
    expect(
      nextCharacterBirthday('2030-01-01T00:00:00Z', DateTime.utc(2026)),
      isNull,
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('birthday card fits enlarged text in $brightness', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final created = DateTime.now()
          .toUtc()
          .subtract(const Duration(days: 3652))
          .toIso8601String();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(brightness: brightness),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
            child: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 188,
                  child: CharacterBirthdayCard(created: created),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Next birthday'), findsOneWidget);
      expect(find.text('11th birthday'), findsOneWidget);
      expect(find.byKey(const ValueKey('birthday-date')), findsOneWidget);
      expect(find.byKey(const ValueKey('birthday-countdown')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('birthday card uses the selected language and date format', (
    tester,
  ) async {
    final created = DateTime.now()
        .toUtc()
        .subtract(const Duration(days: 3652))
        .toIso8601String();
    for (final entry in {
      'de': 'Nächster Geburtstag',
      'es': 'Próximo cumpleaños',
      'fr': 'Prochain anniversaire',
      'zh': '下次生日',
    }.entries) {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(entry.key),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 188,
                child: CharacterBirthdayCard(created: created),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final date = nextCharacterBirthday(created, DateTime.now())!.date;
      final dateText = tester.widget<Text>(
        find.byKey(const ValueKey('birthday-date')),
      );
      expect(find.text(entry.value), findsOneWidget);
      expect(dateText.data, DateFormat.yMMMd(entry.key).format(date));
      expect(tester.takeException(), isNull, reason: entry.key);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('birthday card localizes today and unavailable dates', (
    tester,
  ) async {
    Widget card(String created) => MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: [
        ...GlobalMaterialLocalizations.delegates,
        ...AppLocalizations.localizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: CharacterBirthdayCard(created: created)),
    );

    final created = DateTime.now()
        .toUtc()
        .subtract(const Duration(days: 365))
        .toIso8601String();
    await tester.pumpWidget(card(created));
    await tester.pump();
    expect(find.text('Heute'), findsOneWidget);
    await tester.pumpWidget(card('invalid'));
    await tester.pump();
    expect(find.text('Geburtstag nicht verfügbar'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('crafting disciplines remain accessible in the narrow box', (
    tester,
  ) async {
    final names = [
      'Armorsmith',
      'Artificer',
      'Chef',
      'Huntsman',
      'Jeweler',
      'Leatherworker',
      'Scribe',
      'Tailor',
      'Weaponsmith',
    ];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...AppLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 96,
              child: CharacterCraftingCard(
                craftingList: [
                  for (var i = 0; i < names.length; i++)
                    Crafting(
                      discipline: names[i],
                      rating: 100 + i,
                      active: true,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final scroll = find.descendant(
      of: find.byType(CharacterCraftingCard),
      matching: find.byType(SingleChildScrollView),
    );
    expect(tester.widgetList<Image>(find.byType(Image)), hasLength(9));
    await tester.drag(scroll, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('108')).dx, inInclusiveRange(0, 96));
    expect(tester.takeException(), isNull);
  });

  testWidgets('open character build retries and shows refreshed details', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final characters = _CharacterRepository(dio)..release.complete();
    characters.character.buildTabs.single.build = Build(
      name: 'Example build',
      profession: 'Guardian',
    );
    final builds = _BuildRepository(dio)..incomplete = true;
    final bloc = CharacterBloc(
      characterRepository: characters,
      buildRepository: builds,
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (state) => state is LoadedCharactersState && state.detailsLoaded,
    );
    bloc
      ..add(LoadCharactersEvent())
      ..add(LoadCharacterDetailsEvent());
    await loaded;
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CharacterBuildPage(characterName: 'Example', tab: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Example build'), findsOneWidget);
    expect(find.text('Some build details are unavailable.'), findsOneWidget);
    builds.incomplete = false;
    await tester.tap(find.text('Retry character details'));
    await tester.pumpAndSettle();
    expect(find.text('Example build'), findsOneWidget);
    expect(find.text('Some build details are unavailable.'), findsNothing);
  });

  testWidgets('equipment shows missing item and retry recovers in place', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final characters = _CharacterRepository(dio)..release.complete();
    final service = characters.itemService as _ItemService;
    service.missingItems = {42};
    final bloc = CharacterBloc(
      characterRepository: characters,
      buildRepository: _BuildRepository(dio),
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (state) => state is LoadedCharactersState && state.detailsLoaded,
    );
    bloc
      ..add(LoadCharactersEvent())
      ..add(LoadCharacterDetailsEvent());
    await loaded;
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: EquipmentPage(
            characters.character,
            characters.character.equipmentTabs.single,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ID 42'), findsOneWidget);
    expect(find.text('Some item details are unavailable.'), findsOneWidget);
    service.missingItems = {};
    await tester.tap(find.text('Retry character details'));
    await tester.pumpAndSettle();
    expect(find.text('ID 42'), findsNothing);
    expect(find.text('Some item details are unavailable.'), findsNothing);
  });

  testWidgets('gathering tools come from character equipment on every tab', (
    tester,
  ) async {
    final dio = Dio();
    addTearDown(dio.close);
    final characters = _CharacterRepository(dio)..release.complete();
    characters.character.equipment = [
      Equipment(id: 101, slot: 'Sickle'),
      Equipment(id: 102, slot: 'Axe'),
      Equipment(id: 103, slot: 'Pick'),
    ];
    characters.character.equipmentTabs.add(
      EquipmentTab(
        tab: 2,
        isActive: false,
        name: 'Other gear',
        equipment: [Equipment(id: 43, slot: 'Helm')],
      ),
    );
    final service = characters.itemService as _ItemService;
    service.missingItems = {102};
    final bloc = CharacterBloc(
      characterRepository: characters,
      buildRepository: _BuildRepository(dio),
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (state) => state is LoadedCharactersState && state.detailsLoaded,
    );
    bloc
      ..add(LoadCharactersEvent())
      ..add(LoadCharacterDetailsEvent());
    await loaded;

    for (final tab in characters.character.equipmentTabs) {
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: EquipmentPage(characters.character, tab),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (widget) => widget is ItemBox && widget.item?.id == 101,
        ),
        findsOneWidget,
      );
      expect(find.text('ID 102'), findsOneWidget);
      expect(find.text('Some item details are unavailable.'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is ItemBox && widget.item?.id == 103,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ItemBox && widget.item?.id == (tab.tab == 1 ? 42 : 43),
        ),
        findsOneWidget,
      );
    }

    service.missingItems = {};
    await tester.tap(find.text('Retry character details'));
    await tester.pumpAndSettle();
    expect(find.text('ID 102'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ItemBox && widget.item?.id == 102,
      ),
      findsOneWidget,
    );
    final emptySlots = find
        .byWidgetPredicate((widget) => widget is ItemBox && widget.displayEmpty)
        .evaluate()
        .length;
    characters.character.equipment.removeWhere((entry) => entry.slot == 'Pick');
    bloc.add(RefreshCharacterDetailsEvent());
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ItemBox && widget.item?.id == 103,
      ),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ItemBox && widget.displayEmpty,
      ),
      findsNWidgets(emptySlots + 1),
    );
  });

  test(
    'character item metadata failures preserve entries and recover',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final json = makeCharacter().toJson();
      json['bags'] = [
        {
          'id': 5,
          'size': 2,
          'inventory': [
            {'id': 8, 'count': 3, 'skin': 99},
            {'id': 9, 'count': 2},
          ],
        },
      ];
      final character = Character.fromJson(json);
      final service = _ItemService(dio)..missingItems = {7, 9};
      final repository = CharacterRepository(
        characterService: CharacterService(dio: dio),
        itemService: service,
      );
      await repository.getCharacterItems([character]);
      final gear = character.equipmentTabs.single.equipment.single;
      expect(gear.itemInfo?.id, 42);
      expect(gear.metadataIncomplete, isTrue);
      expect(character.bags.single.inventory.first.count, 3);
      expect(character.bags.single.inventory.first.metadataIncomplete, isTrue);
      expect(character.bags.single.inventory.last.count, 2);
      expect(character.bags.single.inventory.last.itemInfo, isNull);
      service.missingItems = {};
      await repository.getCharacterItems([character]);
      expect(gear.metadataIncomplete, isFalse);
      expect(gear.upgradesInfo.single.id, 7);
      expect(character.bags.single.inventory.last.metadataIncomplete, isFalse);
      expect(character.bags.single.inventory.first.metadataIncomplete, isTrue);
    },
  );

  for (final failedItems in [true, false]) {
    testWidgets(
      'character ${failedItems ? "item" : "build"} detail failure leaves the other section usable',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final dio = Dio();
        addTearDown(dio.close);
        final characters = _CharacterRepository(dio)
          ..release.complete()
          ..failDetails = failedItems;
        final builds = _BuildRepository(dio)..failDetails = !failedItems;
        final bloc = CharacterBloc(
          characterRepository: characters,
          buildRepository: builds,
        );
        addTearDown(bloc.close);
        final loaded = bloc.stream.firstWhere(
          (state) => state is LoadedCharactersState && state.detailsError,
        );
        bloc
          ..add(LoadCharactersEvent())
          ..add(LoadCharacterDetailsEvent());
        await loaded;
        await tester.pumpWidget(
          BlocProvider.value(
            value: bloc,
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: [
                ...GlobalMaterialLocalizations.delegates,
                ...AppLocalizations.localizationsDelegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Column(
                  children: [
                    Expanded(
                      child: CharacterDetailsBuilder(
                        characterName: 'Example',
                        section: CharacterDetailsSection.items,
                        builder: (_, __) => const Text('Items ready'),
                      ),
                    ),
                    Expanded(
                      child: CharacterDetailsBuilder(
                        characterName: 'Example',
                        section: CharacterDetailsSection.builds,
                        builder: (_, __) => const Text('Builds ready'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(failedItems ? 'Builds ready' : 'Items ready'),
          findsOneWidget,
        );
        expect(find.text('Click here to try again'), findsOneWidget);
        characters.failDetails = false;
        builds.failDetails = false;
        await tester.tap(find.text('Click here to try again'));
        await tester.pumpAndSettle();
        expect(find.text('Items ready'), findsOneWidget);
        expect(find.text('Builds ready'), findsOneWidget);
        expect(characters.itemCalls, failedItems ? 2 : 1);
        expect(builds.calls, failedItems ? 1 : 2);
      },
    );
  }

  testWidgets('character metadata failures preserve characters and retry', (
    tester,
  ) async {
    final character = makeCharacter()..title = 12;
    final api = ApiFixture({
      Urls.charactersUrl: [character.toJson()],
      Urls.titlesUrl: [],
      Urls.professionsUrl: [
        {'id': 'Guardian', 'name': 'Guardian'},
      ],
    });
    addTearDown(api.dio.close);
    api.statusCodes[Urls.professionsUrl] = 503;
    final bloc = CharacterBloc(
      characterRepository: CharacterRepository(
        characterService: CharacterService(dio: api.dio),
        itemService: _ItemService(api.dio),
      ),
      buildRepository: _BuildRepository(api.dio),
    );
    addTearDown(bloc.close);
    bloc.add(LoadCharactersEvent());
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: CharactersPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Example'), findsOneWidget);
    expect(find.textContaining('Level 80 Asura Guardian'), findsOneWidget);
    expect(
      find.text('Some character title or profession details are unavailable.'),
      findsOneWidget,
    );
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: CharactersPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Personnages'), findsOneWidget);
    expect(find.text('Niveau 80 Asura Guardian'), findsOneWidget);
    expect(
      find.text(
        'Certains détails du titre ou de la profession sont indisponibles.',
      ),
      findsOneWidget,
    );
    api.statusCodes.clear();
    api.responses[Urls.titlesUrl] = [
      {'id': 12, 'name': 'A title'},
    ];
    await tester.tap(find.text('Réessayer les détails du personnage'));
    await tester.pumpAndSettle();
    final loaded = bloc.state as LoadedCharactersState;
    expect(loaded.characters.single.titleName, 'A title');
    expect(loaded.characters.single.professionInfo!.name, 'Guardian');
    expect(
      find.text(
        'Certains détails du titre ou de la profession sont indisponibles.',
      ),
      findsNothing,
    );
    expect(api.requests.where((r) => r.path == Urls.titlesUrl), hasLength(2));
  });

  test('character preserves optional tabs and equipment through JSON', () {
    final character = makeCharacter();
    expect(character.guild, isNull);
    expect(character.title, isNull);
    expect(character.bags, isEmpty);
    expect(character.buildTabs.single.build, isNull);
    final copy = Character.fromJson(character.toJson());
    expect(copy.buildTabs.single.build, isNull);
    expect(copy.equipmentTabs.single.equipment.single.upgrades, [7, null]);
    expect(copy.equipmentTabs.single.equipment.single.skin, isNull);
  });

  test('equipment resolves references and reports missing items', () {
    final gear = Equipment.fromJson({
      'id': 42,
      'upgrades': [7, null],
      'infusions': [8],
      'skin': 3,
      'tabs': [1, 2],
    });
    final skin = Skin(id: 3, name: 'Skin', type: 'Armor', rarity: 'Basic');
    gear.resolveDetails([item(42), item(7), item(8)], [skin]);
    expect(gear.itemInfo?.id, 42);
    expect(gear.upgradesInfo.single.id, 7);
    expect(gear.infusionsInfo.single.id, 8);
    expect(gear.skinInfo?.id, 3);
    expect(Equipment.fromJson(gear.toJson()).tabs, [1, 2]);
    expect(() => gear.resolveDetails([item(42)], [skin]), throwsStateError);
  });

  test('character hydration resolves bag, equipment and upgrades', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final character = makeCharacter();
    final copy = character.toJson();
    copy['bags'] = [
      {
        'id': 5,
        'size': 2,
        'inventory': [
          null,
          {'id': 8, 'count': 2},
        ],
      },
    ];
    final withBag = Character.fromJson(copy);
    final service = _ItemService(dio);
    final repository = CharacterRepository(
      characterService: CharacterService(dio: dio),
      itemService: service,
    );
    await repository.getCharacterItems([withBag]);

    expect(service.requestedItems.toSet(), {5, 8, 42, 7});
    expect(withBag.bags.single.itemInfo?.id, 5);
    expect(withBag.bags.single.inventory.last.itemInfo?.id, 8);
    expect(
      withBag.equipmentTabs.single.equipment.single.upgradesInfo.single.id,
      7,
    );
  });

  test(
    'character events are serialized and absent builds stay absent',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final characters = _CharacterRepository(dio);
      final builds = _BuildRepository(dio);
      final bloc = CharacterBloc(
        characterRepository: characters,
        buildRepository: builds,
      );
      addTearDown(bloc.close);
      final states = <CharacterState>[];
      final subscription = bloc.stream.listen(states.add);
      addTearDown(subscription.cancel);

      bloc.add(LoadCharactersEvent());
      await characters.started.future;
      bloc.add(LoadCharacterDetailsEvent());
      characters.release.complete();
      await bloc.stream.firstWhere(
        (state) => state is LoadedCharactersState && state.detailsLoaded,
      );
      expect(states.whereType<ErrorCharactersState>(), isEmpty);
      expect(builds.received, isEmpty);
      expect((states.last as LoadedCharactersState).detailsLoaded, isTrue);

      characters.failDetails = true;
      final error = bloc.stream.firstWhere(
        (state) => state is LoadedCharactersState && state.detailsError,
      );
      bloc.add(LoadCharacterDetailsEvent());
      expect((await error as LoadedCharactersState).detailsError, isTrue);

      characters.failDetails = false;
      final recovered = bloc.stream.firstWhere(
        (state) => state is LoadedCharactersState && state.detailsLoaded,
      );
      bloc.add(LoadCharacterDetailsEvent());
      expect((await recovered as LoadedCharactersState).detailsError, isFalse);
    },
  );

  test('failed character refresh cannot resurrect cached details', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final characters = _CharacterRepository(dio)..release.complete();
    final bloc = CharacterBloc(
      characterRepository: characters,
      buildRepository: _BuildRepository(dio),
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere((s) => s is LoadedCharactersState);
    bloc.add(LoadCharactersEvent());
    await loaded;
    characters.loadError = StateError('Characters unavailable');
    final failed = bloc.stream.firstWhere((s) => s is ErrorCharactersState);
    bloc.add(RefreshCharacterDetailsEvent());
    await failed;
    final next = bloc.stream.first;
    bloc.add(LoadCharacterDetailsEvent());
    expect(await next, isA<ErrorCharactersState>());
  });

  for (final status in [403, 503]) {
    test(
      'character loading reports HTTP $status and retries the same schema',
      () async {
        final api = ApiFixture({
          Urls.charactersUrl: [makeCharacter().toJson()],
          Urls.titlesUrl: [],
          Urls.professionsUrl: [
            {'id': 'Guardian', 'name': 'Guardian'},
          ],
        });
        addTearDown(api.dio.close);
        api.statusCodes[Urls.charactersUrl] = status;
        final bloc = CharacterBloc(
          characterRepository: CharacterRepository(
            characterService: CharacterService(dio: api.dio),
            itemService: _ItemService(api.dio),
          ),
          buildRepository: _BuildRepository(api.dio),
        );
        addTearDown(bloc.close);
        final failed = bloc.stream.firstWhere((s) => s is ErrorCharactersState);
        bloc.add(LoadCharactersEvent());
        await failed;
        api.statusCodes.clear();
        final loaded = bloc.stream.firstWhere(
          (s) => s is LoadedCharactersState,
        );
        bloc.add(LoadCharactersEvent());
        expect(
          (await loaded as LoadedCharactersState).characters.single.name,
          'Example',
        );
        expect(
          api.requests
              .where((r) => r.path == Urls.charactersUrl)
              .map((r) => r.headers['X-Schema-Version']),
          ['2020-07-01T00:00:00Z', '2020-07-01T00:00:00Z'],
        );
      },
    );
  }

  for (final screenWidth in [320.0, 411.0]) {
    testWidgets('character layout and refresh at width $screenWidth', (
      tester,
    ) async {
      tester.view.physicalSize = Size(screenWidth, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final dio = Dio();
      addTearDown(dio.close);
      final characters = _CharacterRepository(dio)..release.complete();
      characters.character.crafting = [
        Crafting(discipline: 'Weaponsmith', rating: 500, active: true),
      ];
      final bloc = CharacterBloc(
        characterRepository: characters,
        buildRepository: _BuildRepository(dio),
      );
      addTearDown(bloc.close);
      final loaded = bloc.stream.firstWhere((s) => s is LoadedCharactersState);
      bloc.add(LoadCharactersEvent());
      await loaded;
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: bloc),
            BlocProvider<AccountBloc>.value(value: _AccountBloc()),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: CharacterPage(characters.character),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Next birthday'), findsOneWidget);
      expect(find.byType(CharacterCraftingCard), findsOneWidget);
      expect(find.text('500'), findsOneWidget);
      final birthday = find.byType(CharacterBirthdayCard);
      final crafting = find.byType(CharacterCraftingCard);
      expect(tester.getTopLeft(birthday).dy, tester.getTopLeft(crafting).dy);
      expect(
        tester.getTopLeft(birthday).dx,
        lessThan(tester.getTopLeft(crafting).dx),
      );
      final boxes = find.byType(CompanionInfoBox);
      final first = boxes.at(0);
      final second = boxes.at(1);
      final third = boxes.at(2);
      expect(
        tester.getTopLeft(birthday).dx,
        closeTo(tester.getTopLeft(first).dx, 0.01),
      );
      expect(
        tester.getTopRight(birthday).dx,
        closeTo(tester.getTopRight(second).dx, 0.01),
      );
      expect(
        tester.getTopLeft(crafting).dx,
        closeTo(tester.getTopLeft(third).dx, 0.01),
      );
      expect(
        tester.getTopRight(crafting).dx,
        closeTo(tester.getTopRight(third).dx, 0.01),
      );
      expect(tester.getSize(birthday).height, tester.getSize(crafting).height);
      final heading = find.text('Next birthday');
      final date = find.byKey(const ValueKey('birthday-date'));
      final birthdayNumber = find.textContaining(
        RegExp(r'^\d+(st|nd|rd|th) birthday$'),
      );
      final countdown = find.byKey(const ValueKey('birthday-countdown'));
      expect(tester.getTopLeft(heading).dy, tester.getTopLeft(date).dy);
      expect(
        tester.getTopLeft(birthdayNumber).dy,
        tester.getTopLeft(countdown).dy,
      );
      expect(
        tester.getTopLeft(heading).dy,
        lessThan(tester.getTopLeft(birthdayNumber).dy),
      );
      expect(
        find.descendant(
          of: find.byType(CharacterCraftingCard),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );
      characters.character = makeCharacter(itemId: 84)..level = 79;
      bloc.add(LoadCharactersEvent());
      await tester.pumpAndSettle();
      expect(find.text('79'), findsOneWidget);
      expect(find.byType(CharacterCraftingCard), findsNothing);
      expect(find.byType(CharacterBirthdayCard), findsOneWidget);
      await tester.ensureVisible(find.text('Equipment'));
      await tester.tap(find.text('Equipment'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<ItemBox>(find.byType(ItemBox))
            .where((box) => box.item != null)
            .map((box) => box.item!.id),
        [84],
      );
      expect(characters.character.equipmentTabs.single.name, 'Gear');
    });
  }

  testWidgets('character overview labels fit in every supported language', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dio = Dio();
    addTearDown(dio.close);
    final characters = _CharacterRepository(dio)..release.complete();
    characters.character.crafting = [
      Crafting(discipline: 'Weaponsmith', rating: 500, active: true),
    ];
    final bloc = CharacterBloc(
      characterRepository: characters,
      buildRepository: _BuildRepository(dio),
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere((s) => s is LoadedCharactersState);
    bloc.add(LoadCharactersEvent());
    await loaded;
    for (final language in ['en', 'de', 'es', 'fr', 'zh']) {
      final strings = lookupAppLocalizations(Locale(language));
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: bloc),
            BlocProvider<AccountBloc>.value(value: _AccountBloc()),
          ],
          child: MaterialApp(
            locale: Locale(language),
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: CharacterPage(characters.character),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(strings.level), findsOneWidget, reason: language);
      expect(
        find.text(strings.craftingDisciplines),
        findsOneWidget,
        reason: language,
      );
      expect(find.text(strings.equipment), findsOneWidget, reason: language);
      expect(find.text(strings.builds), findsOneWidget, reason: language);
      expect(find.text(strings.inventory), findsOneWidget, reason: language);
      expect(tester.takeException(), isNull, reason: language);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('French character detail screens show localized fallback text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dio = Dio();
    addTearDown(dio.close);
    final characters = _CharacterRepository(dio)..release.complete();
    characters.character.equipmentTabs.single.name = '';
    characters.character.bags = [Bags(id: 777, size: 20, inventory: [])];
    characters.character.buildTabs.add(
      BuildTab(
        tab: 2,
        isActive: true,
        build: Build(name: '', profession: 'Guardian'),
      ),
    );
    (characters.itemService as _ItemService).missingItems = {42, 777};
    final bloc = CharacterBloc(
      characterRepository: characters,
      buildRepository: _BuildRepository(dio)..incomplete = true,
    );
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere(
      (s) => s is LoadedCharactersState && s.detailsLoaded,
    );
    bloc.add(LoadCharactersEvent());
    bloc.add(LoadCharacterDetailsEvent());
    await loaded;
    for (final (page, expected) in <(Widget, String)>[
      (
        EquipmentSelectionPage(characters.character),
        'Modèle d’équipement sans nom',
      ),
      (
        CharacterBuildSelectionPage(characters.character),
        'Configuration 1 indisponible',
      ),
      (InventoryPage(characters.character), 'Sac indisponible'),
      (
        EquipmentPage(
          characters.character,
          characters.character.equipmentTabs.single,
        ),
        'Certains détails d’objets sont indisponibles.',
      ),
    ]) {
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            locale: const Locale('fr'),
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(expected), findsOneWidget);
      if (page is CharacterBuildSelectionPage) {
        expect(find.text('Configuration sans nom'), findsOneWidget);
        expect(
          find.text('Certains détails sont indisponibles'),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull, reason: expected);
    }
    characters.loadError = StateError('Characters unavailable');
    bloc.add(RefreshCharacterDetailsEvent());
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Une erreur s’est produite lors du chargement des détails du personnage',
      ),
      findsOneWidget,
    );
    expect(find.text('Vérifiez votre connexion Internet'), findsOneWidget);
    characters.loadError = null;
    await tester.ensureVisible(find.text('Appuyez ici pour réessayer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appuyez ici pour réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('ID 42'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final (name, page) in <(String, Widget Function(Character))>[
    ('equipment', (c) => EquipmentPage(c, c.equipmentTabs.single)),
    ('equipment selection', EquipmentSelectionPage.new),
    ('build selection', CharacterBuildSelectionPage.new),
    ('inventory', InventoryPage.new),
  ]) {
    testWidgets('$name stays open on refresh failure and retries fresh data', (
      tester,
    ) async {
      final dio = Dio();
      addTearDown(dio.close);
      final characters = _CharacterRepository(dio)..release.complete();
      final bloc = CharacterBloc(
        characterRepository: characters,
        buildRepository: _BuildRepository(dio),
      );
      addTearDown(bloc.close);
      final loaded = bloc.stream.firstWhere(
        (s) => s is LoadedCharactersState && s.detailsLoaded,
      );
      bloc.add(LoadCharactersEvent());
      bloc.add(LoadCharacterDetailsEvent());
      await loaded;
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => page(characters.character),
                    ),
                  ),
                  child: const Text('Open details'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open details'));
      await tester.pumpAndSettle();
      characters.loadError = StateError('Characters unavailable');
      bloc.add(RefreshCharacterDetailsEvent());
      await tester.pumpAndSettle();
      expect(find.text('Click here to try again'), findsOneWidget);
      characters.loadError = null;
      characters.character = makeCharacter(itemId: 84);
      await tester.tap(find.text('Click here to try again'));
      await tester.pumpAndSettle();
      expect(find.text('Click here to try again'), findsNothing);
      expect(find.text('Open details'), findsNothing);
      if (name == 'equipment') {
        expect(
          tester
              .widgetList<ItemBox>(find.byType(ItemBox))
              .where((box) => box.item != null)
              .map((box) => box.item!.id),
          [84],
        );
        characters.character = makeCharacter()..equipmentTabs = [];
        bloc.add(RefreshCharacterDetailsEvent());
        await tester.pumpAndSettle();
        expect(
          find.text('Something went wrong while loading the equipment tab'),
          findsOneWidget,
        );
      }
      if (name == 'inventory') {
        characters.empty = true;
        bloc.add(RefreshCharacterDetailsEvent());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Click here to try again'), findsOneWidget);
      }
    });
  }
}

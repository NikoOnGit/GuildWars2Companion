import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/models/specialization.dart';
import 'package:guildwars2_companion/features/build/repositories/build.dart';
import 'package:guildwars2_companion/features/build/services/build.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/models/equipment.dart';
import 'package:guildwars2_companion/features/character/repositories/character.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';

Character makeCharacter() => Character.fromJson({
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
          'id': 42,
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
        itemService: ItemService(dio: dio),
      );
  final started = Completer<void>();
  final release = Completer<void>();
  final character = makeCharacter();
  bool failDetails = false;

  @override
  Future<List<Character>> getCharacters() async {
    started.complete();
    await release.future;
    return [character];
  }

  @override
  Future<void> getCharacterItems(List<Character> characters) async {
    if (failDetails) throw StateError('Item lookup failed');
  }
}

class _BuildRepository extends BuildRepository {
  _BuildRepository(Dio dio) : super(buildService: BuildService(dio: dio));
  List<Build>? received;

  @override
  Future<void> fillBuildInformation(
    List<Build> builds, {
    List<Specialization>? fetchedSpecializations,
  }) async {
    received = builds;
  }
}

class _ItemService extends ItemService {
  _ItemService(Dio dio) : super(dio: dio);
  List<int> requestedItems = [];

  @override
  Future<List<Item>> getItems(List<int> ids) async {
    requestedItems = ids;
    return ids.map(item).toList();
  }

  @override
  Future<List<Skin>> getSkins(List<int> ids) async => [];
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
    },
  );
}

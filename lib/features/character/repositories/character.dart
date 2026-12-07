import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/models/equipment.dart';
import 'package:guildwars2_companion/features/character/models/profession.dart';
import 'package:guildwars2_companion/features/character/models/title.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/item_references.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';

class CharacterRepository {
  final CharacterService characterService;
  final ItemService itemService;

  CharacterRepository({
    required this.characterService,
    required this.itemService,
  });

  Future<List<Character>> getCharacters() async {
    final networkResults = await Future.wait([
      characterService.getCharacters(),
      characterService.getTitles(),
      characterService.getProfessions(),
    ]);

    final characters = networkResults[0] as List<Character>;
    final titles = networkResults[1] as List<AccountTitle>;
    final professions = networkResults[2] as List<Profession>;
    for (final character in characters) {
      character.titleName = titles
          .where((title) => title.id == character.title)
          .firstOrNull
          ?.name;
      character.professionInfo = professions
          .where((profession) => profession.id == character.profession)
          .firstOrNull;
      if (character.professionInfo == null) {
        throw StateError('Profession ${character.profession} was not returned');
      }
    }
    return characters;
  }

  Future<void> getCharacterItems(List<Character> characters) async {
    final itemIds = <int>{};
    final skinIds = <int>{};
    for (final character in characters) {
      for (final bag in character.bags) {
        itemIds.add(bag.id);
        for (final entry in bag.inventory.where((item) => item.id != -1)) {
          itemIds.add(entry.id);
          itemIds.addAll(entry.infusions.whereType<int>());
          itemIds.addAll(entry.upgrades.whereType<int>());
          if (entry.skin != null) skinIds.add(entry.skin!);
        }
      }
      for (final entry in _equipmentFor(character)) {
        itemIds.add(entry.id);
        itemIds.addAll(entry.infusions.whereType<int>());
        itemIds.addAll(entry.upgrades.whereType<int>());
        if (entry.skin != null) skinIds.add(entry.skin!);
      }
    }

    final networkResults = await Future.wait([
      itemService.getItems(itemIds.toList()),
      itemService.getSkins(skinIds.toList()),
    ]);
    final items = networkResults[0] as List<Item>;
    final skins = networkResults[1] as List<Skin>;
    for (final character in characters) {
      for (final bag in character.bags) {
        bag.itemInfo = requireItemReference(items, bag.id);
        for (final entry in bag.inventory) {
          entry.resolveDetails(items, skins);
        }
      }
      for (final entry in _equipmentFor(character)) {
        entry.resolveDetails(items, skins);
      }
    }
  }

  Iterable<Equipment> _equipmentFor(Character character) sync* {
    yield* character.equipment;
    for (final tab in character.equipmentTabs) {
      yield* tab.equipment;
    }
  }
}

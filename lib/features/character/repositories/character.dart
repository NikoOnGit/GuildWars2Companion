import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/models/equipment.dart';
import 'package:guildwars2_companion/features/character/models/profession.dart';
import 'package:guildwars2_companion/features/character/models/title.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';

class CharacterRepository {
  final CharacterService characterService;
  final ItemService itemService;
  bool _refreshTitles = false;

  CharacterRepository({
    required this.characterService,
    required this.itemService,
  });

  Future<List<Character>> getCharacters() async {
    final networkResults = await Future.wait([
      characterService.getCharacters(),
      _loadMetadata(
        'titles',
        () => characterService.getTitles(forceRefresh: _refreshTitles),
      ),
      _loadMetadata('professions', characterService.getProfessions),
    ]);

    final characters = networkResults[0] as List<Character>;
    final titles = networkResults[1] as List<AccountTitle>?;
    final professions = networkResults[2] as List<Profession>?;
    _refreshTitles = titles == null;
    for (final character in characters) {
      final matchingTitles =
          titles?.where((title) => title.id == character.title).toList() ??
          <AccountTitle>[];
      character.titleDetailsIncomplete =
          character.title != null &&
          (matchingTitles.length != 1 ||
              matchingTitles.single.name.trim().isEmpty);
      character.titleName =
          character.title == null || character.titleDetailsIncomplete
          ? null
          : matchingTitles.single.name;
      if (character.titleDetailsIncomplete) _refreshTitles = true;
      final matchingProfessions =
          professions
              ?.where((profession) => profession.id == character.profession)
              .toList() ??
          <Profession>[];
      character.professionDetailsIncomplete =
          matchingProfessions.length != 1 ||
          matchingProfessions.single.name.trim().isEmpty;
      character.professionInfo = !character.professionDetailsIncomplete
          ? matchingProfessions.single
          : null;
      if (character.titleDetailsIncomplete ||
          character.professionDetailsIncomplete) {
        debugPrint('Character title or profession metadata unavailable');
      }
    }
    return characters;
  }

  Future<T?> _loadMetadata<T>(String name, Future<T> Function() load) async {
    try {
      return await load();
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel ||
          error.type == DioExceptionType.unknown)
        rethrow;
      debugPrint('Character $name unavailable: ${error.type.name}');
    } on TypeError catch (error) {
      debugPrint('Invalid character $name response: $error');
    } on FormatException catch (error) {
      debugPrint('Invalid character $name response: ${error.message}');
    }
    return null;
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

    void onMetadataFailure(Object error, StackTrace stackTrace) {
      debugPrint('Character item metadata unavailable: ${error.runtimeType}');
    }

    final networkResults = await Future.wait([
      itemService.getAvailableItems(
        itemIds.toList(),
        onFailure: onMetadataFailure,
      ),
      itemService.getAvailableSkins(
        skinIds.toList(),
        onFailure: onMetadataFailure,
      ),
    ]);
    final items = {
      for (final item in networkResults[0] as List<Item>) item.id: item,
    };
    final skins = {
      for (final skin in networkResults[1] as List<Skin>) skin.id: skin,
    };
    for (final character in characters) {
      for (final bag in character.bags) {
        bag.itemInfo = items[bag.id];
        if (bag.itemInfo == null)
          debugPrint('Character bag ${bag.id} was not returned');
        for (final entry in bag.inventory) {
          entry.resolveAvailableDetails(items, skins);
          if (entry.metadataIncomplete)
            debugPrint('Character item ${entry.id} has missing metadata');
        }
      }
      for (final entry in _equipmentFor(character)) {
        entry.resolveAvailableDetails(items, skins);
        if (entry.metadataIncomplete)
          debugPrint('Character item ${entry.id} has missing metadata');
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

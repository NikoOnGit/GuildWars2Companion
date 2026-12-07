import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/models/equipment.dart';
import 'package:guildwars2_companion/features/character/models/profession.dart';
import 'package:guildwars2_companion/features/character/models/title.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:meta/meta.dart';

class CharacterRepository {
  final CharacterService characterService;
  final ItemService itemService;

  CharacterRepository({
    required this.characterService,
    required this.itemService
  });

  Future<List<Character>> getCharacters() async {
    List networkResults = await Future.wait([
      characterService.getCharacters(),
      characterService.getTitles(),
      characterService.getProfessions()
    ]);

    List<Character> characters = networkResults[0];
    List<AccountTitle> titles = networkResults[1];
    List<Profession> professions = networkResults[2];

    characters.forEach((c) {
      c.titleName = titles.firstWhere((t) => t.id == c.title, orElse: () => AccountTitle(name: '')).name;
      c.professionInfo = professions.firstWhere((p) => p.id == c.profession, orElse: () => null);
      c.professionColor = GuildWarsUtil.getProfessionColor(c.profession);
    });

    return characters;
  }

  Future<void> getCharacterItems(List<Character> characters) async {
    List<int> itemIds = _getItemIds(characters);
    List<int> skinIds = _getSkinIds(characters);

    List networkResults = await Future.wait([
      itemService.getItems(itemIds),
      itemService.getSkins(skinIds),
    ]);

    List<Item> items = networkResults[0];
    List<Skin> skins = networkResults[1];
    
    characters.forEach((c) {
      c.bags.forEach((b) {
        b.itemInfo = items.firstWhere((i) => i.id == b.id, orElse: () => null);
        b.inventory.where((i) => i.id != -1).forEach((inventory) {
          _fillInventoryItemInfo(inventory, items, skins);
        });
      });
      c.equipment.forEach((e) {
        _fillEquipmentInfo(e, items, skins);
      });
      c.equipmentTabs.forEach((et) {
        et.equipment.forEach((e) {
          _fillEquipmentInfo(e, items, skins);
        });
      });
    });
  }

  List<int> _getItemIds(List<Character> characters) {
    List<int> itemIds = [];
    characters.forEach((c) {
      c.bags.forEach((b) {
        itemIds.add(b.id);
        b.inventory.where((i) => i.id != -1).forEach((item) {
          itemIds.add(item.id);

          if (item.infusions.isNotEmpty) {
            itemIds.addAll(item.infusions.where((inf) => inf != null).toList());
          }

          if (item.upgrades.isNotEmpty) {
            itemIds.addAll(item.upgrades.where((up) => up != null).toList());
          }
        });
      });
      itemIds.addAll(c.equipment.map((e) => e.id).toList());
      c.equipment.where((e) => e.infusions.isNotEmpty)
        .forEach((e) => itemIds.addAll(e.infusions.where((inf) => inf != null).toList()));
      c.equipment.where((e) => e.upgrades.isNotEmpty)
        .forEach((e) => itemIds.addAll(e.upgrades.where((up) => up != null).toList()));
      c.equipmentTabs.forEach((et) {
        itemIds.addAll(et.equipment.map((e) => e.id).toList());
        et.equipment.where((e) => e.infusions.isNotEmpty)
          .forEach((e) => itemIds.addAll(e.infusions.where((inf) => inf != null).toList()));
        et.equipment.where((e) => e.upgrades.isNotEmpty)
          .forEach((e) => itemIds.addAll(e.upgrades.where((up) => up != null).toList()));
      });
    });
    return itemIds.toSet().toList();
  }

  List<int> _getSkinIds(List<Character> characters) {
    List<int> skinIds = [];
    characters.forEach((c) {
      c.bags.forEach((b) {
        skinIds.addAll(b.inventory.where((i) => i.id != -1).map((i) => i.skin).toList());
      });
      skinIds.addAll(c.equipment.where((e) => e.skin != null).map((e) => e.skin).toList());
      c.equipmentTabs.forEach((et) {
        skinIds.addAll(et.equipment.where((e) => e.skin != null).map((e) => e.skin).toList());
      });
    });
    return skinIds.toSet().toList();
  }

  void _fillInventoryItemInfo(InventoryItem inventory, List<Item> items, List<Skin> skins) {
    inventory.itemInfo = items.firstWhere((i) => i.id == inventory.id, orElse: () => null);

    inventory.skinInfo = skins.firstWhere((i) => i.id == inventory.skin, orElse: () => null);

    if (inventory.infusions.isNotEmpty) {
      inventory.infusionsInfo = [];
      inventory.infusions.where((inf) => inf != null).forEach((inf) {
        Item infusion = items.firstWhere((i) => i.id == inf, orElse: () => null);

        inventory.infusionsInfo.add(infusion);
      });
    }
    
    if (inventory.upgrades.isNotEmpty) {
      inventory.upgradesInfo = [];
      inventory.upgrades.where((up) => up != null).forEach((up) {
        Item upgrade = items.firstWhere((i) => i.id == up, orElse: () => null);

        inventory.upgradesInfo.add(upgrade);
      });
    }
  }

  void _fillEquipmentInfo(Equipment equipment, List<Item> items, List<Skin> skins) {
    equipment.itemInfo = items.firstWhere((i) => i.id == equipment.id, orElse: () => null);

    equipment.skinInfo = skins.firstWhere((i) => i.id == equipment.skin, orElse: () => null);

    if (equipment.infusions.isNotEmpty) {
      equipment.infusionsInfo = [];
      equipment.infusions.where((inf) => inf != null).forEach((inf) {
        Item infusion = items.firstWhere((i) => i.id == inf, orElse: () => null);

        equipment.infusionsInfo.add(infusion);
      });
    }
    
    if (equipment.upgrades.isNotEmpty) {
      equipment.upgradesInfo = [];
      equipment.upgrades.where((up) => up != null).forEach((up) {
        Item upgrade = items.firstWhere((i) => i.id == up, orElse: () => null);

        equipment.upgradesInfo.add(upgrade);
      });
    }
  }
}
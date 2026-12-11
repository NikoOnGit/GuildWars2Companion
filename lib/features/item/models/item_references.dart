import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';

Item requireItemReference(List<Item> items, int id) {
  final item = items.where((value) => value.id == id).firstOrNull;
  if (item == null) {
    throw StateError('Item $id was not returned');
  }
  return item;
}

Skin requireSkinReference(List<Skin> skins, int id) {
  final skin = skins.where((value) => value.id == id).firstOrNull;
  if (skin == null) {
    throw StateError('Skin $id was not returned');
  }
  return skin;
}

typedef AvailableItemDetails = ({
  Item? item,
  Skin? skin,
  List<Item> upgrades,
  List<Item> infusions,
  bool incomplete,
});

AvailableItemDetails availableItemDetails(
  int id,
  int? skinId,
  List<int?> upgrades,
  List<int?> infusions,
  Map<int, Item> items,
  Map<int, Skin> skins,
) {
  final item = items[id];
  final skin = skins[skinId];
  final upgradeIds = upgrades.whereType<int>().toList();
  final infusionIds = infusions.whereType<int>().toList();
  final foundUpgrades = upgradeIds
      .map((id) => items[id])
      .whereType<Item>()
      .toList();
  final foundInfusions = infusionIds
      .map((id) => items[id])
      .whereType<Item>()
      .toList();
  return (
    item: item,
    skin: skin,
    upgrades: foundUpgrades,
    infusions: foundInfusions,
    incomplete:
        item == null ||
        (skinId != null && skin == null) ||
        foundUpgrades.length != upgradeIds.length ||
        foundInfusions.length != infusionIds.length,
  );
}

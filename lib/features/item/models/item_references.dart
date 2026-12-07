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

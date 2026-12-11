import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/item_references.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';

class Equipment {
  int id;
  String? slot;
  List<int?> upgrades;
  List<Item> upgradesInfo = [];
  String? binding;
  List<int?> infusions;
  List<Item> infusionsInfo = [];
  List<int> tabs;
  int? skin;
  Item? itemInfo;
  Skin? skinInfo;
  bool metadataIncomplete = false;

  Equipment({
    required this.id,
    this.slot,
    this.upgrades = const [],
    this.binding,
    this.infusions = const [],
    this.tabs = const [],
    this.skin,
  });

  Equipment.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      slot = json['slot'] as String?,
      binding = json['binding'] as String?,
      upgrades = (json['upgrades'] as List?)?.cast<int?>() ?? [],
      infusions = (json['infusions'] as List?)?.cast<int?>() ?? [],
      tabs = (json['tabs'] as List?)?.cast<int>() ?? [],
      skin = json['skin'] as int?;

  void resolveDetails(List<Item> items, List<Skin> skins) {
    itemInfo = requireItemReference(items, id);
    final skinId = skin;
    skinInfo = skinId == null ? null : requireSkinReference(skins, skinId);
    upgradesInfo = upgrades
        .whereType<int>()
        .map((id) => requireItemReference(items, id))
        .toList();
    infusionsInfo = infusions
        .whereType<int>()
        .map((id) => requireItemReference(items, id))
        .toList();
  }

  void resolveAvailableDetails(Map<int, Item> items, Map<int, Skin> skins) {
    final details = availableItemDetails(
      id,
      skin,
      upgrades,
      infusions,
      items,
      skins,
    );
    itemInfo = details.item;
    skinInfo = details.skin;
    upgradesInfo = details.upgrades;
    infusionsInfo = details.infusions;
    metadataIncomplete = details.incomplete;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'slot': slot,
    'upgrades': upgrades,
    'binding': binding,
    'infusions': infusions,
    'tabs': tabs,
    'skin': skin,
  };
}

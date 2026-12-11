import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/item_references.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';

class InventoryItem {
  int id;
  int count;
  int? skin;
  List<int?> upgrades;
  List<Item> upgradesInfo = [];
  String? binding;
  List<int?> infusions;
  List<Item> infusionsInfo = [];
  int? charges;
  Item? itemInfo;
  Skin? skinInfo;
  bool metadataIncomplete = false;

  InventoryItem({
    required this.id,
    required this.count,
    this.binding,
    this.charges,
    this.skin,
    this.upgrades = const [],
    this.infusions = const [],
  });

  InventoryItem.empty() : this(id: -1, count: 0);

  InventoryItem.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      count = json['count'] as int,
      binding = json['binding'] as String?,
      charges = json['charges'] as int?,
      skin = json['skin'] as int?,
      upgrades = (json['upgrades'] as List?)?.cast<int?>() ?? [],
      infusions = (json['infusions'] as List?)?.cast<int?>() ?? [];

  void resolveDetails(List<Item> items, List<Skin> skins) {
    if (id == -1) return;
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
    if (id == -1) return;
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
    'count': count,
    'binding': binding,
    'charges': charges,
    'skin': skin,
    'upgrades': upgrades,
    'infusions': infusions,
  };
}

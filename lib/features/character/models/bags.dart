import 'package:guildwars2_companion/features/item/models/inventory.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';

class Bags {
  int id;
  int size;
  List<InventoryItem> inventory;
  Item? itemInfo;

  Bags({required this.id, required this.size, required this.inventory});

  Bags.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      size = json['size'] as int,
      inventory =
          (json['inventory'] as List?)
              ?.map(
                (entry) => entry == null
                    ? InventoryItem.empty()
                    : InventoryItem.fromJson(entry),
              )
              .toList() ??
          [];

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['size'] = this.size;
    data['inventory'] = this.inventory
        .map((v) => v.id == -1 ? null : v.toJson())
        .toList();
    return data;
  }
}

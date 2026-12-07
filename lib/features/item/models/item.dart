import 'package:guildwars2_companion/features/item/models/item_details.dart';

class Item {
  String name;
  String? description;
  String type;
  int level;
  String rarity;
  int vendorValue;
  int id;
  String? icon;
  ItemDetails details;
  List<String> flags;

  Item({
    required this.name,
    this.description,
    required this.type,
    required this.level,
    required this.rarity,
    required this.vendorValue,
    required this.id,
    this.icon,
    required this.details,
    required this.flags,
  });

  Item.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      description = json['description'] as String?,
      type = json['type'] as String,
      level = json['level'] as int,
      rarity = json['rarity'] as String,
      vendorValue = json['vendor_value'] as int,
      id = json['id'] as int,
      icon = json['icon'] as String?,
      details = json['details'] != null
          ? ItemDetails.fromJson(json['details'] as Map<String, dynamic>)
          : ItemDetails(),
      flags = (json['flags'] as List?)?.cast<String>().toSet().toList() ?? [];

  Item.fromDb(Map<String, dynamic> item)
    : id = item['id'] as int,
      name = item['name'] as String,
      description = item['description'] as String?,
      type = item['type'] as String,
      rarity = item['rarity'] as String,
      icon = item['icon'] as String?,
      level = item['level'] as int,
      vendorValue = item['vendorValue'] as int,
      details = ItemDetails(
        type: item['details_type'] as String?,
        weightClass: item['details_weightClass'] as String?,
        unlockType: item['details_unlockType'] as String?,
        name: item['details_name'] as String?,
        description: item['details_description'] as String?,
        defense: item['details_defense'] as int?,
        size: item['details_size'] as int?,
        durationMs: item['details_durationMs'] as int?,
        charges: item['details_charges'] as int?,
        minPower: item['details_minPower'] as int?,
        maxPower: item['details_maxPower'] as int?,
      ),
      flags = item['flags'] == null || item['flags'] == ''
          ? []
          : (item['flags'] as String).split(';');

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['description'] = this.description;
    data['type'] = this.type;
    data['level'] = this.level;
    data['rarity'] = this.rarity;
    data['vendor_value'] = this.vendorValue;
    data['id'] = this.id;
    data['icon'] = this.icon;
    data['details'] = this.details.toJson();
    data['flags'] = this.flags;
    return data;
  }

  Map<String, dynamic> toDb() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['description'] = this.description;
    data['type'] = this.type;
    data['level'] = this.level;
    data['rarity'] = this.rarity;
    data['vendorValue'] = this.vendorValue;
    data['id'] = this.id;
    data['icon'] = this.icon;

    data['details_type'] = details.type;
    data['details_weightClass'] = details.weightClass;
    data['details_unlockType'] = details.unlockType;
    data['details_name'] = details.name;
    data['details_description'] = details.description;
    data['details_defense'] = details.defense;
    data['details_size'] = details.size;
    data['details_durationMs'] = details.durationMs;
    data['details_charges'] = details.charges;
    data['details_minPower'] = details.minPower;
    data['details_maxPower'] = details.maxPower;
    data['flags'] = flags.join(';');
    return data;
  }
}

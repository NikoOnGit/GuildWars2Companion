import 'package:guildwars2_companion/features/item/models/item.dart';

class Material {
  int id;
  int category;
  int count;
  Item? itemInfo;

  Material({required this.id, required this.category, required this.count});

  Material.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      category = json['category'] as int,
      count = json['count'] as int;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['category'] = this.category;
    data['count'] = this.count;
    return data;
  }
}

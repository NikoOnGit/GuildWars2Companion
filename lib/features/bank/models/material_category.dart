import 'package:guildwars2_companion/features/bank/models/material.dart';

class MaterialCategory {
  int id;
  String name;
  List<int> itemsIds;
  List<Material> materials = [];
  int order;
  bool metadataAvailable;

  MaterialCategory({
    required this.id,
    required this.name,
    required this.itemsIds,
    required this.order,
    this.metadataAvailable = true,
  });

  MaterialCategory.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      metadataAvailable = true,
      name = json['name'] as String,
      itemsIds = (json['items'] as List).cast<int>(),
      order = json['order'] as int;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['items'] = this.itemsIds;
    data['order'] = this.order;
    return data;
  }
}

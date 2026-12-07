class Skin {
  String name;
  String type;
  String rarity;
  int id;
  String? icon;

  Skin({
    required this.name,
    required this.type,
    required this.rarity,
    required this.id,
    this.icon,
  });

  Skin.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      type = json['type'] as String,
      rarity = json['rarity'] as String,
      id = json['id'] as int,
      icon = json['icon'] as String?;

  Skin.fromDb(Map<String, dynamic> item)
    : id = item['id'] as int,
      name = item['name'] as String,
      type = item['type'] as String,
      rarity = item['rarity'] as String,
      icon = item['icon'] as String?;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['type'] = this.type;
    data['rarity'] = this.rarity;
    data['id'] = this.id;
    data['icon'] = this.icon;
    return data;
  }

  Map<String, dynamic> toDb() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['type'] = this.type;
    data['rarity'] = this.rarity;
    data['id'] = this.id;
    data['icon'] = this.icon;
    return data;
  }
}

class GameMap {
  int id;
  String name;
  int minLevel;
  int maxLevel;
  int defaultFloor;
  String type;
  int regionId;
  String regionName;
  int continentId;
  String continentName;

  GameMap({
    required this.id,
    required this.name,
    required this.minLevel,
    required this.maxLevel,
    required this.defaultFloor,
    required this.type,
    required this.regionId,
    required this.regionName,
    required this.continentId,
    required this.continentName,
  });

  GameMap.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      name = json['name'] as String,
      minLevel = json['min_level'] as int,
      maxLevel = json['max_level'] as int,
      defaultFloor = json['default_floor'] as int,
      type = json['type'] as String,
      regionId = json['region_id'] as int,
      regionName = json['region_name'] as String,
      continentId = json['continent_id'] as int,
      continentName = json['continent_name'] as String;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['min_level'] = this.minLevel;
    data['max_level'] = this.maxLevel;
    data['default_floor'] = this.defaultFloor;
    data['type'] = this.type;
    data['region_id'] = this.regionId;
    data['region_name'] = this.regionName;
    data['continent_id'] = this.continentId;
    data['continent_name'] = this.continentName;
    return data;
  }
}

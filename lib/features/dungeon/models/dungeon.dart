import 'dart:ui';

class Dungeon {
  String name;
  String id;
  String location;
  Color color;
  List<DungeonPath> paths;

  Dungeon({
    required this.name,
    required this.id,
    required this.color,
    required this.paths,
    required this.location,
  });

  Dungeon.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      location = json['location'] as String,
      color = Color.fromARGB(
        json['color']['a'],
        json['color']['r'],
        json['color']['g'],
        json['color']['b'],
      ),
      paths = (json['paths'] as List)
          .map((j) => DungeonPath.fromJson(j))
          .toList();
}

class DungeonPath {
  String id;
  String name;
  int coin;
  int level;
  bool completed;

  DungeonPath({
    required this.id,
    required this.name,
    required this.coin,
    required this.level,
    this.completed = false,
  });

  DungeonPath.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      coin = json['coin'] as int,
      level = json['level'] as int,
      completed = false;
}

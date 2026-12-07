import 'package:guildwars2_companion/features/event/models/event_segment.dart';

class WorldBoss {
  String name;
  String id;
  String location;
  String waypoint;
  int level;
  bool hardDifficulty;
  bool completed;
  late MetaEventSegment segment;

  WorldBoss({
    required this.name,
    required this.location,
    required this.id,
    this.completed = false,
    required this.hardDifficulty,
    required this.level,
    required this.waypoint,
  });

  WorldBoss.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      location = json['location'] as String,
      waypoint = json['waypoint'] as String,
      level = json['level'] as int,
      hardDifficulty = json['hardDifficulty'] as bool,
      completed = false;
}

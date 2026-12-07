class Raid {
  String name;
  String id;
  String region;
  List<RaidCheckpoint> checkpoints;

  Raid({
    required this.name,
    required this.id,
    required this.region,
    required this.checkpoints,
  });

  Raid.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      region = json['region'] as String,
      checkpoints = (json['checkpoints'] as List)
          .map((j) => RaidCheckpoint.fromJson(j))
          .toList();
}

class RaidCheckpoint {
  String id;
  String name;
  bool completed;

  RaidCheckpoint({
    required this.id,
    required this.name,
    this.completed = false,
  });

  RaidCheckpoint.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      completed = false;
}

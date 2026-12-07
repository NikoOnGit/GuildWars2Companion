class Mastery {
  int id;
  String name;
  String requirement;
  int order;
  String background;
  String region;
  List<MasteryLevel> levels;
  int? level;

  Mastery({
    required this.id,
    required this.name,
    required this.requirement,
    required this.order,
    required this.background,
    required this.region,
    required this.levels,
    this.level,
  });

  Mastery.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      name = json['name'] as String,
      requirement = json['requirement'] as String,
      order = json['order'] as int,
      background = json['background'] as String,
      region = json['region'] as String,
      levels = (json['levels'] as List)
          .map((entry) => MasteryLevel.fromJson(entry))
          .toList();

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['requirement'] = this.requirement;
    data['order'] = this.order;
    data['background'] = this.background;
    data['region'] = this.region;
    data['levels'] = this.levels.map((v) => v.toJson()).toList();
    return data;
  }
}

class MasteryLevel {
  String name;
  String description;
  String instruction;
  String icon;
  int pointCost;
  int expCost;
  bool done = false;
  String? region;

  MasteryLevel({
    required this.name,
    required this.description,
    required this.instruction,
    required this.icon,
    required this.pointCost,
    required this.expCost,
  });

  MasteryLevel.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      description = json['description'] as String,
      instruction = json['instruction'] as String,
      icon = json['icon'] as String,
      pointCost = json['point_cost'] as int,
      expCost = json['exp_cost'] as int;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['description'] = this.description;
    data['instruction'] = this.instruction;
    data['icon'] = this.icon;
    data['point_cost'] = this.pointCost;
    data['exp_cost'] = this.expCost;
    return data;
  }
}

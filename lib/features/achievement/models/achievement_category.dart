import 'package:guildwars2_companion/features/achievement/models/achievement.dart';

class AchievementCategory {
  int id;
  String name;
  String description;
  int order;
  String icon;
  List<int> achievements;
  List<String> regions = [];
  List<Achievement> achievementsInfo = [];
  List<int> unavailableAchievementIds = [];
  int? completedAchievements;

  AchievementCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.order,
    required this.icon,
    required this.achievements,
  });

  AchievementCategory.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      name = json['name'] as String,
      description = json['description'] as String,
      order = json['order'] as int,
      icon = json['icon'] as String,
      achievements = List<int>.from(json['achievements'] as List);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['description'] = this.description;
    data['order'] = this.order;
    data['icon'] = this.icon;
    data['achievements'] = this.achievements;
    return data;
  }
}

import 'package:guildwars2_companion/features/achievement/models/achievement_category.dart';

class AchievementGroup {
  String id;
  String name;
  String description;
  int order;
  List<int> categories;
  List<String> regions = [];
  List<AchievementCategory> categoriesInfo = [];
  List<int> unavailableCategoryIds = [];

  AchievementGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.order,
    required this.categories,
  });

  AchievementGroup.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      description = json['description'] as String,
      order = json['order'] as int,
      categories = List<int>.from(json['categories'] as List);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['description'] = this.description;
    data['order'] = this.order;
    data['categories'] = this.categories;
    return data;
  }
}

import 'package:guildwars2_companion/features/build/models/skill_trait.dart';

class Specialization {
  int id;
  String name;
  String profession;
  bool elite;
  List<int> minorTraits;
  List<int> majorTraits;
  String icon;
  String background;

  late List<SkillTrait?> minorTraitDetails;
  late List<SkillTrait?> majorTraitDetails;

  Specialization({
    required this.id,
    required this.name,
    required this.profession,
    required this.elite,
    required this.minorTraits,
    required this.majorTraits,
    required this.icon,
    required this.background,
  });

  Specialization.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      name = json['name'] as String,
      profession = json['profession'] as String,
      elite = json['elite'] as bool,
      minorTraits = (json['minor_traits'] as List).cast<int>(),
      majorTraits = (json['major_traits'] as List).cast<int>(),
      icon = json['icon'] as String,
      background = json['background'] as String;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['profession'] = this.profession;
    data['elite'] = this.elite;
    data['minor_traits'] = this.minorTraits;
    data['major_traits'] = this.majorTraits;
    data['icon'] = this.icon;
    data['background'] = this.background;
    return data;
  }
}

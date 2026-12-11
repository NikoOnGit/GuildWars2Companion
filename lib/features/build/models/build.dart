import 'package:guildwars2_companion/features/build/models/skill_trait.dart';
import 'package:guildwars2_companion/features/build/models/specialization.dart';

class Build {
  String name;
  String profession;
  List<BuildSpecialization>? specializations;
  BuildSkillset? skills;
  BuildSkillset? aquaticSkills;
  bool metadataIncomplete = false;

  Build({
    required this.name,
    required this.profession,
    this.specializations,
    this.skills,
    this.aquaticSkills,
  });

  Build.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      profession = json['profession'] as String,
      specializations = (json['specializations'] as List?)
          ?.map((j) => BuildSpecialization.fromJson(j))
          .toList(),
      skills = json['skills'] != null
          ? BuildSkillset.fromJson(json['skills'])
          : null,
      aquaticSkills = json['aquatic_skills'] != null
          ? BuildSkillset.fromJson(json['aquatic_skills'])
          : null;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['profession'] = this.profession;
    if (this.specializations != null) {
      data['specializations'] = this.specializations!
          .map((v) => v.toJson())
          .toList();
    }
    if (this.skills != null) {
      data['skills'] = this.skills!.toJson();
    }
    if (this.aquaticSkills != null) {
      data['aquatic_skills'] = this.aquaticSkills!.toJson();
    }
    return data;
  }
}

class BuildSpecialization {
  int? id;
  List<int?> traits;

  Specialization? specializationDetails;

  BuildSpecialization({required this.id, required this.traits});

  BuildSpecialization.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int?,
      traits = (json['traits'] as List).cast<int?>();

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['traits'] = this.traits;
    return data;
  }
}

class BuildSkillset {
  int? heal;
  List<int?> utilities;
  int? elite;

  SkillTrait? healDetails;
  List<SkillTrait?> utilityDetails;
  SkillTrait? eliteDetails;

  BuildSkillset({
    required this.heal,
    required this.utilities,
    required this.elite,
  }) : utilityDetails = List.filled(utilities.length, null);

  BuildSkillset.fromJson(Map<String, dynamic> json)
    : heal = json['heal'] as int?,
      utilities = (json['utilities'] as List).cast<int?>(),
      elite = json['elite'] as int?,
      utilityDetails = List.filled((json['utilities'] as List).length, null);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['heal'] = this.heal;
    data['utilities'] = this.utilities;
    data['elite'] = this.elite;
    return data;
  }
}

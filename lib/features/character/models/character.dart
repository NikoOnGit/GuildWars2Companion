import 'dart:ui';

import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/character/models/bags.dart';
import 'package:guildwars2_companion/features/character/models/crafting.dart';
import 'package:guildwars2_companion/features/character/models/equipment.dart';
import 'package:guildwars2_companion/features/character/models/profession.dart';

class Character {
  String name;
  String race;
  String gender;
  String profession;
  Profession? professionInfo;
  Color get professionColor => GuildWarsUtil.getProfessionColor(profession);
  int level;
  String? guild;
  int age;
  String created;
  int deaths;
  List<Crafting> crafting;
  int? title;
  String? titleName;
  bool titleDetailsIncomplete = false;
  bool professionDetailsIncomplete = false;
  List<Equipment> equipment;
  List<BuildTab> buildTabs;
  List<EquipmentTab> equipmentTabs;
  List<Bags> bags;

  Character({
    required this.name,
    required this.race,
    required this.gender,
    required this.profession,
    required this.level,
    required this.age,
    required this.created,
    required this.deaths,
    this.guild,
    this.title,
    this.crafting = const [],
    this.equipment = const [],
    this.buildTabs = const [],
    this.equipmentTabs = const [],
    this.bags = const [],
  });

  Character.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      race = json['race'] as String,
      gender = json['gender'] as String,
      profession = json['profession'] as String,
      level = json['level'] as int,
      guild = json['guild'] as String?,
      age = json['age'] as int,
      created = json['created'] as String,
      deaths = json['deaths'] as int,
      title = json['title'] as int?,
      crafting =
          (json['crafting'] as List?)
              ?.map((value) => Crafting.fromJson(value))
              .toList() ??
          [],
      buildTabs =
          (json['build_tabs'] as List?)
              ?.map((value) => BuildTab.fromJson(value))
              .toList() ??
          [],
      equipmentTabs =
          (json['equipment_tabs'] as List?)
              ?.map((value) => EquipmentTab.fromJson(value))
              .toList() ??
          [],
      equipment =
          (json['equipment'] as List?)
              ?.map((value) => Equipment.fromJson(value))
              .toList() ??
          [],
      bags =
          (json['bags'] as List?)
              ?.where((value) => value != null)
              .map((value) => Bags.fromJson(value))
              .toList() ??
          [];

  Map<String, dynamic> toJson() => {
    'name': name,
    'race': race,
    'gender': gender,
    'profession': profession,
    'level': level,
    'guild': guild,
    'age': age,
    'created': created,
    'deaths': deaths,
    'title': title,
    'crafting': crafting.map((value) => value.toJson()).toList(),
    'equipment': equipment.map((value) => value.toJson()).toList(),
    'build_tabs': buildTabs.map((value) => value.toJson()).toList(),
    'equipment_tabs': equipmentTabs.map((value) => value.toJson()).toList(),
    'bags': bags.map((value) => value.toJson()).toList(),
  };
}

class EquipmentTab {
  int tab;
  bool isActive;
  String name;
  List<Equipment> equipment;

  EquipmentTab({
    required this.tab,
    required this.isActive,
    required this.name,
    this.equipment = const [],
  });

  EquipmentTab.fromJson(Map<String, dynamic> json)
    : tab = json['tab'] as int,
      isActive = json['is_active'] as bool,
      name = json['name'] as String,
      equipment =
          (json['equipment'] as List?)
              ?.map((value) => Equipment.fromJson(value))
              .toList() ??
          [];

  Map<String, dynamic> toJson() => {
    'tab': tab,
    'is_active': isActive,
    'name': name,
    'equipment': equipment.map((value) => value.toJson()).toList(),
  };
}

class BuildTab {
  int tab;
  bool isActive;
  Build? build;

  BuildTab({required this.tab, required this.isActive, this.build});

  BuildTab.fromJson(Map<String, dynamic> json)
    : tab = json['tab'] as int,
      isActive = json['is_active'] as bool,
      build = json['build'] == null ? null : Build.fromJson(json['build']);

  Map<String, dynamic> toJson() => {
    'tab': tab,
    'is_active': isActive,
    'build': build?.toJson(),
  };
}

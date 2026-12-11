import 'dart:convert';

import 'package:guildwars2_companion/features/achievement/models/achievement_progress.dart';
import 'package:guildwars2_companion/features/character/models/title.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/mini.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';

class Achievement {
  int id;
  String? icon;
  String name;
  String? description;
  String? requirement;
  String? lockedText;
  List<int> prerequisites;
  List<Achievement> prerequisitesInfo = [];
  List<AchievementBits> bits;
  List<AchievementTiers> tiers;
  List<AchievementRewards> rewards;
  AchievementProgress? progress;
  int? pointCap;
  bool loading = false;
  bool loaded = false;
  bool itemDetailsIncomplete = false;
  bool skinDetailsIncomplete = false;
  bool miniDetailsIncomplete = false;
  bool titleDetailsIncomplete = false;
  String? categoryName;
  bool favorite = false;
  int maxPoints = 0;

  Achievement({
    required this.id,
    required this.name,
    this.icon,
    this.description,
    this.requirement,
    this.lockedText,
    this.prerequisites = const [],
    this.bits = const [],
    this.tiers = const [],
    this.rewards = const [],
    this.pointCap,
  });

  Achievement.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      icon = json['icon'] as String?,
      name = json['name'] as String,
      description = json['description'] as String?,
      requirement = json['requirement'] as String?,
      lockedText = json['locked_text'] as String?,
      prerequisites = List<int>.from(json['prerequisites'] as List? ?? []),
      bits =
          (json['bits'] as List?)
              ?.map((value) => AchievementBits.fromJson(value))
              .toList() ??
          [],
      tiers =
          (json['tiers'] as List?)
              ?.map((value) => AchievementTiers.fromJson(value))
              .toList() ??
          [],
      rewards =
          (json['rewards'] as List?)
              ?.map((value) => AchievementRewards.fromJson(value))
              .toList() ??
          [],
      pointCap = json['point_cap'] as int?;

  Achievement.fromDb(Map<String, dynamic> row)
    : id = row['id'] as int,
      icon = row['icon'] as String?,
      name = row['name'] as String,
      description = row['description'] as String?,
      requirement = row['requirement'] as String?,
      lockedText = row['lockedText'] as String?,
      prerequisites = row['prerequisites'] == null || row['prerequisites'] == ''
          ? []
          : (row['prerequisites'] as String).split(';').map(int.parse).toList(),
      bits = row['bits'] == null
          ? []
          : (json.decode(row['bits'] as String) as List)
                .map((value) => AchievementBits.fromJson(value))
                .toList(),
      tiers = row['tiers'] == null
          ? []
          : (json.decode(row['tiers'] as String) as List)
                .map((value) => AchievementTiers.fromJson(value))
                .toList(),
      rewards = row['rewards'] == null
          ? []
          : (json.decode(row['rewards'] as String) as List)
                .map((value) => AchievementRewards.fromJson(value))
                .toList(),
      pointCap = row['pointCap'] as int?;

  void updatePoints() {
    final progress = this.progress;
    var tierPoints = 0;
    if (progress != null) {
      progress.points = 0;
    }
    for (final tier in tiers) {
      tierPoints += tier.points;
      if (progress != null &&
          ((progress.current ?? 0) >= tier.count ||
              (progress.done && pointCap == null))) {
        progress.points += tier.points;
      }
    }
    if (progress != null) {
      progress.points += tierPoints * progress.repeated;
      final cap = pointCap;
      if (cap != null) {
        if (progress.points > cap) {
          progress.points = cap;
          progress.done = true;
        } else if (progress.points < cap) {
          progress.done = false;
        }
      }
    }
    maxPoints = pointCap ?? tierPoints;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'icon': icon,
    'name': name,
    'description': description,
    'requirement': requirement,
    'locked_text': lockedText,
    'prerequisites': prerequisites,
    'bits': bits.map((value) => value.toJson()).toList(),
    'tiers': tiers.map((value) => value.toJson()).toList(),
    'rewards': rewards.map((value) => value.toJson()).toList(),
    'point_cap': pointCap,
  };

  Map<String, dynamic> toDb() => {
    'id': id,
    'icon': icon,
    'name': name,
    'description': description,
    'requirement': requirement,
    'lockedText': lockedText,
    'pointCap': pointCap,
    if (prerequisites.isNotEmpty) 'prerequisites': prerequisites.join(';'),
    if (bits.isNotEmpty)
      'bits': json.encode(bits.map((v) => v.toJson()).toList()),
    if (tiers.isNotEmpty)
      'tiers': json.encode(tiers.map((v) => v.toJson()).toList()),
    if (rewards.isNotEmpty)
      'rewards': json.encode(rewards.map((v) => v.toJson()).toList()),
  };
}

class AchievementBits {
  String? type;
  String? text;
  int? id;
  Item? item;
  Skin? skin;
  Mini? mini;

  AchievementBits({this.type, this.text, this.id});

  AchievementBits.fromJson(Map<String, dynamic> json)
    : type = json['type'] as String?,
      text = json['text'] as String?,
      id = json['id'] as int?;

  Map<String, dynamic> toJson() => {'type': type, 'text': text, 'id': id};
}

class AchievementTiers {
  int count;
  int points;

  AchievementTiers({required this.count, required this.points});

  AchievementTiers.fromJson(Map<String, dynamic> json)
    : count = json['count'] as int,
      points = json['points'] as int;

  Map<String, dynamic> toJson() => {'count': count, 'points': points};
}

class AchievementRewards {
  String type;
  int? id;
  int? count;
  String? region;
  Item? item;
  AccountTitle? title;

  AchievementRewards({required this.type, this.id, this.count, this.region});

  AchievementRewards.fromJson(Map<String, dynamic> json)
    : type = json['type'] as String,
      id = json['id'] as int?,
      count = json['count'] as int?,
      region = json['region'] as String?;

  Map<String, dynamic> toJson() => {
    'type': type,
    'id': id,
    'count': count,
    'region': region,
  };
}

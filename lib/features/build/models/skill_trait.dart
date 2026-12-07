import 'dart:convert';

class SkillTrait {
  String name;
  List<Fact> facts;
  String? description;
  String? icon;
  String? type;
  String? slot;
  int id;
  int? tier;
  String? chatLink;
  List<Fact> traitedFacts;

  SkillTrait({
    required this.name,
    required this.id,
    this.facts = const [],
    this.description,
    this.icon,
    this.type,
    this.slot,
    this.tier,
    this.chatLink,
    this.traitedFacts = const [],
  });

  SkillTrait.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      facts =
          (json['facts'] as List?)?.map((j) => Fact.fromJson(j)).toList() ?? [],
      description = json['description'] as String?,
      icon = json['icon'] as String?,
      type = json['type'] as String?,
      slot = json['slot'] as String?,
      id = json['id'] as int,
      tier = json['tier'] as int?,
      chatLink = json['chat_link'] as String?,
      traitedFacts =
          (json['traited_facts'] as List?)
              ?.map((j) => Fact.fromJson(j))
              .toList() ??
          [];

  SkillTrait.fromDb(Map<String, dynamic> data)
    : name = data['name'] as String,
      facts = data['facts'] != null
          ? (json.decode(data['facts']) as List)
                .map((fact) => Fact.fromJson(fact))
                .toList()
          : [],
      description = data['description'] as String?,
      icon = data['icon'] as String?,
      type = data['type'] as String?,
      slot = data['slot'] as String?,
      id = data['id'] as int,
      tier = data['tier'] as int?,
      chatLink = data['chatLink'] as String?,
      traitedFacts = data['traitedFacts'] != null
          ? (json.decode(data['traitedFacts']) as List)
                .map((fact) => Fact.fromJson(fact))
                .toList()
          : [];

  Map<String, dynamic> toDb() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['icon'] = this.icon;
    data['name'] = this.name;
    data['description'] = this.description;
    data['type'] = this.type;
    data['slot'] = this.slot;
    data['tier'] = this.tier;
    data['chatLink'] = this.chatLink;

    if (this.facts.isNotEmpty) {
      data['facts'] = json.encode(this.facts.map((b) => b.toJson()).toList());
    }

    if (this.traitedFacts.isNotEmpty) {
      data['traitedFacts'] = json.encode(
        this.traitedFacts.map((t) => t.toJson()).toList(),
      );
    }

    return data;
  }
}

class Fact {
  String? text;
  String? type;
  String? icon;
  int? value;
  int? duration;
  int? hitCount;
  double? dmgMultiplier;
  String? status;
  String? description;
  int? applyCount;
  int? distance;
  double? percent;
  String? finisherType;
  String? fieldType;
  String? target;

  Fact({
    this.text,
    this.type,
    this.icon,
    this.value,
    this.duration,
    this.hitCount,
    this.dmgMultiplier,
    this.status,
    this.description,
    this.applyCount,
    this.distance,
    this.percent,
    this.finisherType,
    this.fieldType,
    this.target,
  });

  Fact.fromJson(Map<String, dynamic> json)
    : text = json['text'] as String?,
      type = json['type'] as String?,
      icon = json['icon'] as String?,
      value = json['value'] is int ? json['value'] as int : null,
      duration = json['duration'] as int?,
      hitCount = json['hit_count'] as int?,
      dmgMultiplier = (json['dmg_multiplier'] as num?)?.toDouble(),
      status = json['status'] as String?,
      description = json['description'] as String?,
      applyCount = json['apply_count'] as int?,
      distance = json['distance'] as int?,
      percent = (json['percent'] as num?)?.toDouble(),
      finisherType = json['finisher_type'] as String?,
      fieldType = json['field_type'] as String?,
      target = json['target'] as String?;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['text'] = this.text;
    data['type'] = this.type;
    data['icon'] = this.icon;
    data['value'] = this.value;
    data['duration'] = this.duration;
    data['hit_count'] = this.hitCount;
    data['dmg_multiplier'] = this.dmgMultiplier;
    data['status'] = this.status;
    data['description'] = this.description;
    data['apply_count'] = this.applyCount;
    data['distance'] = this.distance;
    data['percent'] = this.percent;
    data['finisher_type'] = this.finisherType;
    data['field_type'] = this.fieldType;
    data['target'] = this.target;
    return data;
  }
}

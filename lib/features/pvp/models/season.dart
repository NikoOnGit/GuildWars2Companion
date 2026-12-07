class PvpSeason {
  String id;
  String name;
  String start;
  String end;
  bool active;
  List<PvpDivision> divisions;
  List<PvpSeasonRank>? ranks;

  PvpSeason({
    required this.id,
    required this.name,
    required this.start,
    required this.end,
    required this.active,
    required this.divisions,
    this.ranks,
  });

  PvpSeason.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['name'] as String,
      start = json['start'] as String,
      end = json['end'] as String,
      active = json['active'] as bool,
      divisions = (json['divisions'] as List)
          .map((j) => PvpDivision.fromJson(j))
          .toList(),
      ranks = (json['ranks'] as List?)
          ?.map((j) => PvpSeasonRank.fromJson(j))
          .toList();

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['start'] = this.start;
    data['end'] = this.end;
    data['active'] = this.active;
    data['divisions'] = this.divisions.map((v) => v.toJson()).toList();
    data['ranks'] = this.ranks?.map((v) => v.toJson()).toList();
    return data;
  }
}

class PvpDivision {
  String name;
  List<String> flags;
  String largeIcon;
  String smallIcon;
  String pipIcon;
  List<PvpDivisionTier> tiers;

  PvpDivision({
    required this.name,
    required this.flags,
    required this.largeIcon,
    required this.smallIcon,
    required this.pipIcon,
    required this.tiers,
  });

  PvpDivision.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      flags = (json['flags'] as List).cast<String>(),
      largeIcon = json['large_icon'] as String,
      smallIcon = json['small_icon'] as String,
      pipIcon = json['pip_icon'] as String,
      tiers = (json['tiers'] as List)
          .map((j) => PvpDivisionTier.fromJson(j))
          .toList();

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['flags'] = this.flags;
    data['large_icon'] = this.largeIcon;
    data['small_icon'] = this.smallIcon;
    data['pip_icon'] = this.pipIcon;
    data['tiers'] = this.tiers.map((v) => v.toJson()).toList();
    return data;
  }
}

class PvpDivisionTier {
  int points;

  PvpDivisionTier({required this.points});

  PvpDivisionTier.fromJson(Map<String, dynamic> json)
    : points = json['points'] as int;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['points'] = this.points;
    return data;
  }
}

class PvpSeasonRank {
  String name;
  String description;
  String icon;
  String overlay;
  String overlaySmall;
  List<PvpRankTier> tiers;

  PvpSeasonRank({
    required this.name,
    required this.description,
    required this.icon,
    required this.overlay,
    required this.overlaySmall,
    required this.tiers,
  });

  PvpSeasonRank.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      description = json['description'] as String,
      icon = json['icon'] as String,
      overlay = json['overlay'] as String,
      overlaySmall = json['overlay_small'] as String,
      tiers = (json['tiers'] as List)
          .map((j) => PvpRankTier.fromJson(j))
          .toList();

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['description'] = this.description;
    data['icon'] = this.icon;
    data['overlay'] = this.overlay;
    data['overlay_small'] = this.overlaySmall;
    data['tiers'] = this.tiers.map((v) => v.toJson()).toList();
    return data;
  }
}

class PvpRankTier {
  int rating;

  PvpRankTier({required this.rating});

  PvpRankTier.fromJson(Map<String, dynamic> json)
    : rating = json['rating'] as int;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['rating'] = this.rating;
    return data;
  }
}

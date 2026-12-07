import 'package:guildwars2_companion/features/pvp/models/season.dart';

class PvpStanding {
  PvpStandingStats current;
  PvpStandingStats best;
  String seasonId;
  late PvpSeason season;

  PvpStanding({
    required this.current,
    required this.best,
    required this.seasonId,
  });

  PvpStanding.fromJson(Map<String, dynamic> json)
    : current = PvpStandingStats.fromJson(json['current']),
      best = PvpStandingStats.fromJson(json['best']),
      seasonId = json['season_id'] as String;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['current'] = this.current.toJson();
    data['best'] = this.best.toJson();
    data['season_id'] = this.seasonId;
    return data;
  }
}

class PvpStandingStats {
  int totalPoints;
  int division;
  int tier;
  int points;
  int repeats;
  int? rating;
  int? decay;

  PvpStandingStats({
    required this.totalPoints,
    required this.division,
    required this.tier,
    required this.points,
    required this.repeats,
    this.rating,
    this.decay,
  });

  PvpStandingStats.fromJson(Map<String, dynamic> json)
    : totalPoints = json['total_points'] as int,
      division = json['division'] as int,
      tier = json['tier'] as int,
      points = json['points'] as int,
      repeats = json['repeats'] as int,
      rating = json['rating'] as int?,
      decay = json['decay'] as int?;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total_points'] = this.totalPoints;
    data['division'] = this.division;
    data['tier'] = this.tier;
    data['points'] = this.points;
    data['repeats'] = this.repeats;
    data['rating'] = this.rating;
    data['decay'] = this.decay;
    return data;
  }
}

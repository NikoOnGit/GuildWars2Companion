import 'package:guildwars2_companion/features/pvp/models/map.dart';

class PvpGame {
  String id;
  int mapId;
  late GameMap map;
  String started;
  String ended;
  String result;
  String team;
  String profession;
  String ratingType;
  int ratingChange;
  String? season;
  PvpScores scores;

  PvpGame({
    required this.id,
    required this.mapId,
    required this.started,
    required this.ended,
    required this.result,
    required this.team,
    required this.profession,
    required this.ratingType,
    required this.ratingChange,
    this.season,
    required this.scores,
  });

  PvpGame.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      mapId = json['map_id'] as int,
      started = json['started'] as String,
      ended = json['ended'] as String,
      result = json['result'] as String,
      team = json['team'] as String,
      profession = json['profession'] as String,
      ratingType = json['rating_type'] as String,
      ratingChange = json['rating_change'] as int,
      season = json['season'] as String?,
      scores = PvpScores.fromJson(json['scores']);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['map_id'] = this.mapId;
    data['started'] = this.started;
    data['ended'] = this.ended;
    data['result'] = this.result;
    data['team'] = this.team;
    data['profession'] = this.profession;
    data['rating_type'] = this.ratingType;
    data['rating_change'] = this.ratingChange;
    data['season'] = this.season;
    data['scores'] = this.scores.toJson();
    return data;
  }
}

class PvpScores {
  int red;
  int blue;

  PvpScores({required this.red, required this.blue});

  PvpScores.fromJson(Map<String, dynamic> json)
    : red = json['red'] as int,
      blue = json['blue'] as int;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['red'] = this.red;
    data['blue'] = this.blue;
    return data;
  }
}

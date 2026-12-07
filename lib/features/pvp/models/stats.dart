import 'package:guildwars2_companion/features/pvp/models/rank.dart';

class PvpStats {
  PvpRank? rank;
  int pvpRank;
  int pvpRankPoints;
  int? pvpRankProgressPoints;
  int? pvpRankPointsNeeded;
  int pvpRankRollovers;
  PvpWinLoss? aggregate;
  PvpProfessions? professions;
  PvpLadders? ladders;

  PvpStats({
    required this.pvpRank,
    required this.pvpRankPoints,
    required this.pvpRankRollovers,
    this.aggregate,
    this.professions,
    this.ladders,
  });

  PvpStats.fromJson(Map<String, dynamic> json)
    : pvpRank = json['pvp_rank'] as int,
      pvpRankPoints = json['pvp_rank_points'] as int,
      pvpRankRollovers = json['pvp_rank_rollovers'] as int,
      aggregate = json['aggregate'] == null
          ? null
          : PvpWinLoss.fromJson(json['aggregate']),
      professions = json['professions'] == null
          ? null
          : PvpProfessions.fromJson(json['professions']),
      ladders = json['ladders'] == null
          ? null
          : PvpLadders.fromJson(json['ladders']);

  Map<String, dynamic> toJson() => {
    'pvp_rank': pvpRank,
    'pvp_rank_points': pvpRankPoints,
    'pvp_rank_rollovers': pvpRankRollovers,
    'aggregate': aggregate?.toJson(),
    'professions': professions?.toJson(),
    'ladders': ladders?.toJson(),
  };
}

class PvpWinLoss {
  int wins;
  int losses;
  int desertions;
  int byes;
  int forfeits;

  PvpWinLoss({
    required this.wins,
    required this.losses,
    required this.desertions,
    required this.byes,
    required this.forfeits,
  });

  PvpWinLoss.fromJson(Map<String, dynamic> json)
    : wins = json['wins'] as int,
      losses = json['losses'] as int,
      desertions = json['desertions'] as int,
      byes = json['byes'] as int,
      forfeits = json['forfeits'] as int;

  Map<String, dynamic> toJson() => {
    'wins': wins,
    'losses': losses,
    'desertions': desertions,
    'byes': byes,
    'forfeits': forfeits,
  };
}

class PvpProfessions {
  PvpWinLoss? elementalist;
  PvpWinLoss? guardian;
  PvpWinLoss? mesmer;
  PvpWinLoss? revenant;
  PvpWinLoss? thief;
  PvpWinLoss? warrior;
  PvpWinLoss? necromancer;
  PvpWinLoss? engineer;
  PvpWinLoss? ranger;

  PvpProfessions({
    this.elementalist,
    this.guardian,
    this.mesmer,
    this.revenant,
    this.thief,
    this.warrior,
    this.necromancer,
    this.engineer,
    this.ranger,
  });

  PvpProfessions.fromJson(Map<String, dynamic> json)
    : elementalist = _winLoss(json['elementalist']),
      guardian = _winLoss(json['guardian']),
      mesmer = _winLoss(json['mesmer']),
      revenant = _winLoss(json['revenant']),
      thief = _winLoss(json['thief']),
      warrior = _winLoss(json['warrior']),
      necromancer = _winLoss(json['necromancer']),
      engineer = _winLoss(json['engineer']),
      ranger = _winLoss(json['ranger']);

  Map<String, dynamic> toJson() => {
    'elementalist': elementalist?.toJson(),
    'guardian': guardian?.toJson(),
    'mesmer': mesmer?.toJson(),
    'revenant': revenant?.toJson(),
    'thief': thief?.toJson(),
    'warrior': warrior?.toJson(),
    'necromancer': necromancer?.toJson(),
    'engineer': engineer?.toJson(),
    'ranger': ranger?.toJson(),
  };
}

class PvpLadders {
  PvpWinLoss? none;
  PvpWinLoss? ranked;
  PvpWinLoss? soloarenarated;
  PvpWinLoss? teamarenarated;
  PvpWinLoss? unranked;
  PvpWinLoss? ranked2v2;
  PvpWinLoss? ranked3v3;
  PvpWinLoss? ctfranked;

  PvpLadders({
    this.none,
    this.ranked,
    this.soloarenarated,
    this.teamarenarated,
    this.unranked,
    this.ranked2v2,
    this.ranked3v3,
    this.ctfranked,
  });

  PvpLadders.fromJson(Map<String, dynamic> json)
    : none = _winLoss(json['none']),
      ranked = _winLoss(json['ranked']),
      soloarenarated = _winLoss(json['soloarenarated']),
      teamarenarated = _winLoss(json['teamarenarated']),
      unranked = _winLoss(json['unranked']),
      ranked2v2 = _winLoss(json['2v2ranked']),
      ranked3v3 = _winLoss(json['3v3ranked']),
      ctfranked = _winLoss(json['ctfranked']);

  Map<String, dynamic> toJson() => {
    'none': none?.toJson(),
    'ranked': ranked?.toJson(),
    'soloarenarated': soloarenarated?.toJson(),
    'teamarenarated': teamarenarated?.toJson(),
    'unranked': unranked?.toJson(),
    '2v2ranked': ranked2v2?.toJson(),
    '3v3ranked': ranked3v3?.toJson(),
    'ctfranked': ctfranked?.toJson(),
  };
}

PvpWinLoss? _winLoss(dynamic value) =>
    value == null ? null : PvpWinLoss.fromJson(value as Map<String, dynamic>);

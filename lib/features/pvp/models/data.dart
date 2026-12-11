import 'package:guildwars2_companion/features/pvp/models/game.dart';
import 'package:guildwars2_companion/features/pvp/models/standing.dart';
import 'package:guildwars2_companion/features/pvp/models/stats.dart';

class PvpData {
  final PvpStats? pvpStats;
  final List<PvpStanding>? pvpStandings;
  final List<PvpGame>? pvpGames;
  final bool rankMetadataIncomplete;
  final bool mapMetadataIncomplete;
  final bool seasonMetadataIncomplete;

  PvpData({
    required this.pvpStats,
    required this.pvpStandings,
    required this.pvpGames,
    this.rankMetadataIncomplete = false,
    this.mapMetadataIncomplete = false,
    this.seasonMetadataIncomplete = false,
  });
}

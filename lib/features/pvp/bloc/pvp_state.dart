part of 'pvp_bloc.dart';

@immutable
abstract class PvpState {}

class LoadingPvpState extends PvpState {}

class LoadedPvpState extends PvpState {
  final PvpStats? pvpStats;
  final List<PvpStanding>? pvpStandings;
  final List<PvpGame>? pvpGames;
  final bool rankMetadataIncomplete;
  final bool mapMetadataIncomplete;
  final bool seasonMetadataIncomplete;

  LoadedPvpState({
    required this.pvpStats,
    required this.pvpStandings,
    required this.pvpGames,
    this.rankMetadataIncomplete = false,
    this.mapMetadataIncomplete = false,
    this.seasonMetadataIncomplete = false,
  });
}

class ErrorPvpState extends PvpState {}

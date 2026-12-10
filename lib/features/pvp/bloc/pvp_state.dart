part of 'pvp_bloc.dart';

@immutable
abstract class PvpState {}

class LoadingPvpState extends PvpState {}

class LoadedPvpState extends PvpState {
  final PvpStats pvpStats;
  final List<PvpStanding> pvpStandings;
  final List<PvpGame> pvpGames;
  final bool mapMetadataIncomplete;

  LoadedPvpState({
    required this.pvpStats,
    required this.pvpStandings,
    required this.pvpGames,
    this.mapMetadataIncomplete = false,
  });
}

class ErrorPvpState extends PvpState {}

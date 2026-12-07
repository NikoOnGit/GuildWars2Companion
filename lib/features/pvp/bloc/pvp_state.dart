part of 'pvp_bloc.dart';

@immutable
abstract class PvpState {}

class LoadingPvpState extends PvpState {}

class LoadedPvpState extends PvpState {
  final PvpStats pvpStats;
  final List<PvpStanding> pvpStandings;
  final List<PvpGame> pvpGames;

  LoadedPvpState({
    required this.pvpStats,
    required this.pvpStandings,
    required this.pvpGames,
  });
}

class ErrorPvpState extends PvpState {}

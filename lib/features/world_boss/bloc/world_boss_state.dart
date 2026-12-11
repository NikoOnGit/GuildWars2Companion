part of 'world_boss_bloc.dart';

@immutable
abstract class WorldBossState {}

class LoadingWorldbossesState extends WorldBossState {}

class LoadedWorldbossesState extends WorldBossState {
  final List<WorldBoss> worldBosses;
  final bool includeProgress;

  final bool progressUnavailable;

  LoadedWorldbossesState(
    this.worldBosses,
    this.includeProgress, {
    this.progressUnavailable = false,
  });
}

class ErrorWorldbossesState extends WorldBossState {}

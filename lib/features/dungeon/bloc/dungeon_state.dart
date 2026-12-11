part of 'dungeon_bloc.dart';

@immutable
abstract class DungeonState {}

class LoadingDungeonsState extends DungeonState {}

class LoadedDungeonsState extends DungeonState {
  final List<Dungeon> dungeons;
  final bool includeProgress;

  final bool progressUnavailable;

  LoadedDungeonsState(
    this.dungeons,
    this.includeProgress, {
    this.progressUnavailable = false,
  });
}

class ErrorDungeonsState extends DungeonState {
  final bool includeProgress;

  ErrorDungeonsState(this.includeProgress);
}

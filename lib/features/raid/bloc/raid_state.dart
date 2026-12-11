part of 'raid_bloc.dart';

@immutable
abstract class RaidState {}

class LoadingRaidsState extends RaidState {}

class LoadedRaidsState extends RaidState {
  final List<Raid> raids;
  final bool includeProgress;

  final bool progressUnavailable;

  LoadedRaidsState(
    this.raids,
    this.includeProgress, {
    this.progressUnavailable = false,
  });
}

class ErrorRaidsState extends RaidState {
  final bool includeProgress;

  ErrorRaidsState(this.includeProgress);
}

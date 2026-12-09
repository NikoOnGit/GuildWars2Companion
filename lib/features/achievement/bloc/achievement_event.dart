part of 'achievement_bloc.dart';

@immutable
abstract class AchievementEvent {}

class LoadAchievementsEvent extends AchievementEvent {
  final bool includeProgress;

  LoadAchievementsEvent({required this.includeProgress});
}

class RetryAchievementsEvent extends AchievementEvent {}

class RetryMasteriesEvent extends AchievementEvent {}

class _AchievementsResult extends AchievementEvent {
  final int generation;
  final AchievementData? data;
  final Object? error;
  final StackTrace? stackTrace;

  _AchievementsResult(
    this.generation, {
    this.data,
    this.error,
    this.stackTrace,
  });
}

class _MasteriesResult extends AchievementEvent {
  final int generation;
  final MasteryData? data;
  final Object? error;
  final StackTrace? stackTrace;

  _MasteriesResult(this.generation, {this.data, this.error, this.stackTrace});
}

class LoadAchievementDetailsEvent extends AchievementEvent {
  final int achievementId;

  LoadAchievementDetailsEvent({required this.achievementId});
}

class RefreshAchievementProgressEvent extends AchievementEvent {
  final int achievementId;

  RefreshAchievementProgressEvent({required this.achievementId});
}

class ChangeFavoriteAchievementEvent extends AchievementEvent {
  final int? addAchievementId;
  final int? removeAchievementId;

  ChangeFavoriteAchievementEvent({
    this.addAchievementId,
    this.removeAchievementId,
  });
}

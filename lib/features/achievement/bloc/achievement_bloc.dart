import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_data.dart';
import 'package:guildwars2_companion/features/achievement/repositories/achievement.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery_data.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_group.dart';
import 'package:guildwars2_companion/features/achievement/models/daily.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery.dart';

part 'achievement_event.dart';
part 'achievement_state.dart';

class AchievementBloc extends Bloc<AchievementEvent, AchievementState> {
  final AchievementRepository achievementRepository;

  late AchievementData _achievementData;
  late MasteryData _masteryData;
  bool _includeProgress = false;
  bool _hasLoadedData = false;

  AchievementBloc({required this.achievementRepository})
    : super(LoadingAchievementsState()) {
    on<AchievementEvent>(
      _onEvent,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  Future<void> _onEvent(
    AchievementEvent event,
    Emitter<AchievementState> emit,
  ) async {
    if (event is LoadAchievementsEvent) {
      await _loadAchievements(event.includeProgress, emit);
    } else if (event is LoadAchievementDetailsEvent) {
      await _loadAchievementDetails(event, emit);
    } else if (event is RefreshAchievementProgressEvent) {
      await _refreshAchievementProgress(event, emit);
    } else if (event is ChangeFavoriteAchievementEvent) {
      await _changeFavoriteAchievement(event, emit);
    }
  }

  Future<void> _loadAchievements(
    bool includeProgress,
    Emitter<AchievementState> emit,
  ) async {
    _includeProgress = includeProgress;
    try {
      emit(LoadingAchievementsState());
      _hasLoadedData = false;

      _achievementData = await achievementRepository.getAchievements(
        includeProgress,
      );
      _masteryData = await achievementRepository.getMasteries(includeProgress);
      _hasLoadedData = true;

      emit(_getLoadedAchievementsState());
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ErrorAchievementsState(includeProgress));
    }
  }

  Future<void> _loadAchievementDetails(
    LoadAchievementDetailsEvent event,
    Emitter<AchievementState> emit,
  ) async {
    if (!_hasLoadedData) {
      emit(ErrorAchievementsState(_includeProgress));
      return;
    }

    final achievement = _findAchievement(event.achievementId);
    if (achievement == null) {
      emit(_getLoadedAchievementsState(retryEvent: event));
      return;
    }

    try {
      achievement.loading = true;

      emit(_getLoadedAchievementsState());

      await achievementRepository.loadAchievementDetails(
        achievement,
        _achievementData.achievements,
      );

      emit(_getLoadedAchievementsState());
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      achievement.loading = false;
      achievement.loaded = false;

      emit(_getLoadedAchievementsState(retryEvent: event));
    }
  }

  Future<void> _refreshAchievementProgress(
    RefreshAchievementProgressEvent event,
    Emitter<AchievementState> emit,
  ) async {
    if (!_hasLoadedData) {
      emit(ErrorAchievementsState(_includeProgress));
      return;
    }

    final achievement = _findAchievement(event.achievementId);
    if (achievement == null) {
      emit(_getLoadedAchievementsState(retryEvent: event));
      return;
    }

    try {
      achievement.loading = true;

      emit(_getLoadedAchievementsState());

      await achievementRepository.updateAchievementProgress(achievement);

      emit(_getLoadedAchievementsState());
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      achievement.loading = false;

      emit(_getLoadedAchievementsState(retryEvent: event));
    }
  }

  Future<void> _changeFavoriteAchievement(
    ChangeFavoriteAchievementEvent event,
    Emitter<AchievementState> emit,
  ) async {
    if (!_hasLoadedData) {
      emit(ErrorAchievementsState(_includeProgress));
      return;
    }

    try {
      final addAchievementId = event.addAchievementId;
      if (addAchievementId != null) {
        await achievementRepository.setFavoriteAchievement(addAchievementId);
      }

      final removeAchievementId = event.removeAchievementId;
      if (removeAchievementId != null) {
        await achievementRepository.removeFavoriteAchievement(
          removeAchievementId,
        );
      }

      _achievementData = AchievementData(
        achievementGroups: _achievementData.achievementGroups,
        achievementPoints: _achievementData.achievementPoints,
        achievements: _achievementData.achievements,
        dailies: _achievementData.dailies,
        dailiesTomorrow: _achievementData.dailiesTomorrow,
        fractalDailies: _achievementData.fractalDailies,
        favoriteAchievements: await achievementRepository
            .getFavoriteAchievements(_achievementData.achievements),
      );

      emit(_getLoadedAchievementsState());
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(_getLoadedAchievementsState(retryEvent: event));
    }
  }

  Achievement? _findAchievement(int id) {
    for (final achievement in _achievementData.achievements) {
      if (achievement.id == id) {
        return achievement;
      }
    }
    return null;
  }

  LoadedAchievementsState _getLoadedAchievementsState({
    AchievementEvent? retryEvent,
  }) {
    return LoadedAchievementsState(
      achievementGroups: _achievementData.achievementGroups,
      dailies: _achievementData.dailies,
      masteries: _masteryData.masteries,
      dailiesTomorrow: _achievementData.dailiesTomorrow,
      fractalDailies: _achievementData.fractalDailies,
      achievements: _achievementData.achievements,
      favoriteAchievements: _achievementData.favoriteAchievements,
      includesProgress: _includeProgress,
      achievementPoints: _achievementData.achievementPoints,
      masteryLevel: _masteryData.masteryLevel,
      hasError: retryEvent != null,
      retryEvent: retryEvent,
    );
  }
}

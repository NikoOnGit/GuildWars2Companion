import 'dart:async';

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

  AchievementData? _achievementData;
  MasteryData? _masteryData;
  bool _includeProgress = false;
  ProgressionDataStatus _achievementStatus = ProgressionDataStatus.loading;
  ProgressionDataStatus _masteryStatus = ProgressionDataStatus.loading;
  int _generation = 0;
  // Achievement loads share a mutable definition cache; never overlap them.
  Future<void> _achievementWork = Future.value();
  final List<AchievementEvent> _deferredAchievementEvents = [];
  AchievementEvent? _achievementRetryEvent;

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
      _loadAchievements(event.includeProgress, emit);
    } else if (event is RetryAchievementsEvent) {
      if (_achievementStatus != ProgressionDataStatus.loading) {
        _fetchAchievements(emit);
      }
    } else if (event is RetryMasteriesEvent) {
      if (_masteryStatus != ProgressionDataStatus.loading) {
        _fetchMasteries(emit);
      }
    } else if (event is _AchievementsResult) {
      if (event.generation != _generation) return;
      _achievementData = event.data;
      _achievementStatus = event.error == null
          ? ProgressionDataStatus.available
          : ProgressionDataStatus.unavailable;
      if (event.error != null) addError(event.error!, event.stackTrace);
      emit(_getLoadedAchievementsState());
      final deferred = List<AchievementEvent>.of(_deferredAchievementEvents);
      _deferredAchievementEvents.clear();
      for (final pending in deferred) {
        await _onEvent(pending, emit);
      }
    } else if (event is _MasteriesResult) {
      if (event.generation != _generation) return;
      _masteryData = event.data;
      _masteryStatus = event.error == null
          ? ProgressionDataStatus.available
          : ProgressionDataStatus.unavailable;
      if (event.error != null) addError(event.error!, event.stackTrace);
      emit(_getLoadedAchievementsState());
    } else if (event is LoadAchievementDetailsEvent) {
      if (_achievementStatus == ProgressionDataStatus.loading) {
        _deferredAchievementEvents.add(event);
        return;
      }
      await _loadAchievementDetails(event, emit);
    } else if (event is RefreshAchievementProgressEvent) {
      if (_achievementStatus == ProgressionDataStatus.loading) {
        _deferredAchievementEvents.add(event);
        return;
      }
      await _refreshAchievementProgress(event, emit);
    } else if (event is ChangeFavoriteAchievementEvent) {
      if (_achievementStatus == ProgressionDataStatus.loading) {
        _deferredAchievementEvents.add(event);
        return;
      }
      await _changeFavoriteAchievement(event, emit);
    }
  }

  void _loadAchievements(bool includeProgress, Emitter<AchievementState> emit) {
    _generation++;
    _deferredAchievementEvents.clear();
    _achievementRetryEvent = null;
    _includeProgress = includeProgress;
    _achievementData = null;
    _masteryData = null;
    _achievementStatus = ProgressionDataStatus.loading;
    _masteryStatus = ProgressionDataStatus.loading;
    emit(LoadingAchievementsState());
    _fetchAchievements(emit);
    _fetchMasteries(emit);
  }

  void _fetchAchievements(Emitter<AchievementState> emit) {
    _achievementData = null;
    _achievementRetryEvent = null;
    _achievementStatus = ProgressionDataStatus.loading;
    emit(_getLoadedAchievementsState());
    final generation = _generation;
    final includeProgress = _includeProgress;
    _achievementWork = _achievementWork.then((_) async {
      if (isClosed || generation != _generation) return;
      try {
        final data = await achievementRepository.getAchievements(
          includeProgress,
        );
        if (!isClosed) add(_AchievementsResult(generation, data: data));
      } catch (error, stackTrace) {
        if (!isClosed) {
          add(
            _AchievementsResult(
              generation,
              error: error,
              stackTrace: stackTrace,
            ),
          );
        }
      }
    });
  }

  void _fetchMasteries(Emitter<AchievementState> emit) {
    _masteryData = null;
    _masteryStatus = ProgressionDataStatus.loading;
    emit(_getLoadedAchievementsState());
    final generation = _generation;
    unawaited(
      Future.sync(
        () => achievementRepository.getMasteries(_includeProgress),
      ).then(
        (data) {
          if (!isClosed) add(_MasteriesResult(generation, data: data));
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!isClosed) {
            add(
              _MasteriesResult(
                generation,
                error: error,
                stackTrace: stackTrace,
              ),
            );
          }
        },
      ),
    );
  }

  Future<void> _loadAchievementDetails(
    LoadAchievementDetailsEvent event,
    Emitter<AchievementState> emit,
  ) async {
    _achievementRetryEvent = null;
    final achievementData = _achievementData;
    if (achievementData == null) {
      emit(_getLoadedAchievementsState());
      return;
    }

    final achievement = _findAchievement(event.achievementId);
    if (achievement == null) {
      _achievementRetryEvent = event;
      emit(_getLoadedAchievementsState());
      return;
    }

    try {
      achievement.loading = true;
      achievement.loaded = false;

      emit(_getLoadedAchievementsState());

      await achievementRepository.loadAchievementDetails(
        achievement,
        achievementData.achievements,
      );

      emit(_getLoadedAchievementsState());
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      achievement.loading = false;
      achievement.loaded = false;

      _achievementRetryEvent = event;
      emit(_getLoadedAchievementsState());
    }
  }

  Future<void> _refreshAchievementProgress(
    RefreshAchievementProgressEvent event,
    Emitter<AchievementState> emit,
  ) async {
    _achievementRetryEvent = null;
    if (_achievementData == null) {
      emit(_getLoadedAchievementsState());
      return;
    }

    final achievement = _findAchievement(event.achievementId);
    if (achievement == null) {
      _achievementRetryEvent = event;
      emit(_getLoadedAchievementsState());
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

      _achievementRetryEvent = event;
      emit(_getLoadedAchievementsState());
    }
  }

  Future<void> _changeFavoriteAchievement(
    ChangeFavoriteAchievementEvent event,
    Emitter<AchievementState> emit,
  ) async {
    _achievementRetryEvent = null;
    final achievementData = _achievementData;
    if (achievementData == null) {
      emit(_getLoadedAchievementsState());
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
        achievementGroups: achievementData.achievementGroups,
        achievementPoints: achievementData.achievementPoints,
        incompleteCatalog: achievementData.incompleteCatalog,
        progressUnavailable: achievementData.progressUnavailable,
        groupsUnavailable: achievementData.groupsUnavailable,
        categoriesUnavailable: achievementData.categoriesUnavailable,
        definitionsIncomplete: achievementData.definitionsIncomplete,
        achievements: achievementData.achievements,
        dailies: achievementData.dailies,
        dailiesTomorrow: achievementData.dailiesTomorrow,
        fractalDailies: achievementData.fractalDailies,
        favoriteAchievements: await achievementRepository
            .getFavoriteAchievements(achievementData.achievements),
      );

      emit(_getLoadedAchievementsState());
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      _achievementRetryEvent = event;
      emit(_getLoadedAchievementsState());
    }
  }

  Achievement? _findAchievement(int id) {
    for (final achievement
        in _achievementData?.achievements ?? <Achievement>[]) {
      if (achievement.id == id) {
        return achievement;
      }
    }
    return null;
  }

  LoadedAchievementsState _getLoadedAchievementsState() {
    return LoadedAchievementsState(
      achievementGroups: _achievementData?.achievementGroups ?? [],
      dailies: _achievementData?.dailies,
      masteries: _masteryData?.masteries ?? [],
      dailiesTomorrow: _achievementData?.dailiesTomorrow,
      fractalDailies: _achievementData?.fractalDailies,
      achievements: _achievementData?.achievements ?? [],
      favoriteAchievements: _achievementData?.favoriteAchievements ?? [],
      includesProgress: _includeProgress,
      achievementPoints: _achievementData?.achievementPoints,
      masteryLevel: _masteryData?.masteryLevel,
      hasError: _achievementRetryEvent != null,
      retryEvent: _achievementRetryEvent,
      achievementStatus: _achievementStatus,
      masteryStatus: _masteryStatus,
      incompleteCatalog: _achievementData?.incompleteCatalog ?? false,
      achievementProgressUnavailable:
          _achievementData?.progressUnavailable ?? false,
      groupsUnavailable: _achievementData?.groupsUnavailable ?? false,
      categoriesUnavailable: _achievementData?.categoriesUnavailable ?? false,
      definitionsIncomplete: _achievementData?.definitionsIncomplete ?? false,
      masteryProgressUnavailable: _masteryData?.progressUnavailable ?? false,
    );
  }
}

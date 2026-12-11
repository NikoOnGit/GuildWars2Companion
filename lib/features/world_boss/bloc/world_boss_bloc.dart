import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/meta_event/models/meta_event.dart';
import 'package:guildwars2_companion/features/world_boss/models/world_boss.dart';
import 'package:guildwars2_companion/features/meta_event/repositories/event.dart';
import 'package:guildwars2_companion/features/world_boss/repositories/world_boss.dart';

part 'world_boss_event.dart';
part 'world_boss_state.dart';

class WorldBossBloc extends Bloc<WorldBossEvent, WorldBossState> {
  final MetaEventRepository eventRepository;
  final WorldBossRepository worldBossRepository;

  bool includeProgress = false;

  WorldBossBloc({
    required this.eventRepository,
    required this.worldBossRepository,
  }) : super(LoadingWorldbossesState()) {
    on<LoadWorldbossesEvent>(
      _load,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  Future<void> _load(
    LoadWorldbossesEvent event,
    Emitter<WorldBossState> emit,
  ) async {
    try {
      if (event.showLoading) {
        emit(LoadingWorldbossesState());
      }

      includeProgress = event.includeProgress ?? includeProgress;

      var progressUnavailable = false;
      List<WorldBoss> worldBosses = await worldBossRepository.getWorldBosses(
        includeProgress,
        onProgressUnavailable: () => progressUnavailable = true,
      );
      List<MetaEventSequence> sequences = await worldBossRepository
          .getWorldBossSequences();

      sequences.forEach((s) => eventRepository.processMetaEventSequence(s));

      worldBosses.forEach((w) {
        w.segment = sequences
            .expand((sequence) => sequence.segments)
            .firstWhere(
              (s) => s.id == w.id,
              orElse: () =>
                  throw StateError('Missing schedule for world boss ${w.id}'),
            );
        w.segment.name = w.name;
      });

      worldBosses.sort((a, b) => a.segment.time!.compareTo(b.segment.time!));

      emit(
        LoadedWorldbossesState(
          worldBosses,
          includeProgress,
          progressUnavailable: progressUnavailable,
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ErrorWorldbossesState());
    }
  }
}

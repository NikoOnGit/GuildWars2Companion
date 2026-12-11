import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:guildwars2_companion/features/dungeon/models/dungeon.dart';
import 'package:guildwars2_companion/features/dungeon/repositories/dungeon.dart';
import 'package:meta/meta.dart';

part 'dungeon_event.dart';
part 'dungeon_state.dart';

class DungeonBloc extends Bloc<DungeonEvent, DungeonState> {
  final DungeonRepository dungeonRepository;

  DungeonBloc({required this.dungeonRepository})
    : super(LoadingDungeonsState()) {
    on<LoadDungeonsEvent>(
      _load,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  Future<void> _load(
    LoadDungeonsEvent event,
    Emitter<DungeonState> emit,
  ) async {
    try {
      emit(LoadingDungeonsState());

      var progressUnavailable = false;
      final dungeons = await dungeonRepository.getDungeons(
        event.includeProgress,
        onProgressUnavailable: () => progressUnavailable = true,
      );
      emit(
        LoadedDungeonsState(
          dungeons,
          event.includeProgress,
          progressUnavailable: progressUnavailable,
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ErrorDungeonsState(event.includeProgress));
    }
  }
}

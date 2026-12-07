import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:guildwars2_companion/features/raid/models/raid.dart';
import 'package:guildwars2_companion/features/raid/repositories/raid.dart';
import 'package:meta/meta.dart';

part 'raid_event.dart';
part 'raid_state.dart';

class RaidBloc extends Bloc<RaidEvent, RaidState> {
  final RaidRepository raidRepository;

  RaidBloc({required this.raidRepository}) : super(LoadingRaidsState()) {
    on<LoadRaidsEvent>(
      _load,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  Future<void> _load(LoadRaidsEvent event, Emitter<RaidState> emit) async {
    try {
      emit(LoadingRaidsState());

      emit(
        LoadedRaidsState(
          await raidRepository.getRaids(event.includeProgress),
          event.includeProgress,
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ErrorRaidsState(event.includeProgress));
    }
  }
}

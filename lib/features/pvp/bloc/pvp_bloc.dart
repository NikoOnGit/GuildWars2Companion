import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/features/pvp/models/data.dart';
import 'package:guildwars2_companion/features/pvp/models/game.dart';
import 'package:guildwars2_companion/features/pvp/models/standing.dart';
import 'package:guildwars2_companion/features/pvp/models/stats.dart';
import 'package:guildwars2_companion/features/pvp/repositories/pvp.dart';

part 'pvp_event.dart';
part 'pvp_state.dart';

class PvpBloc extends Bloc<PvpEvent, PvpState> {
  final PvpRepository pvpRepository;

  PvpBloc({required this.pvpRepository}) : super(LoadingPvpState()) {
    on<PvpEvent>(
      _onEvent,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  Future<void> _onEvent(PvpEvent event, Emitter<PvpState> emit) async {
    if (event is LoadPvpEvent) {
      try {
        emit(LoadingPvpState());

        PvpData pvpData = await pvpRepository.getPvpData();

        emit(
          LoadedPvpState(
            pvpGames: pvpData.pvpGames,
            pvpStandings: pvpData.pvpStandings,
            pvpStats: pvpData.pvpStats,
            rankMetadataIncomplete: pvpData.rankMetadataIncomplete,
            mapMetadataIncomplete: pvpData.mapMetadataIncomplete,
            seasonMetadataIncomplete: pvpData.seasonMetadataIncomplete,
          ),
        );
      } catch (error, stackTrace) {
        debugPrintStack(
          label: 'PvP load failed (${error.runtimeType})',
          stackTrace: stackTrace,
          maxFrames: 8,
        );
        addError(error, stackTrace);
        emit(ErrorPvpState());
      }
    } else if (event is ResetPvpEvent) {
      emit(LoadingPvpState());
    }
  }
}

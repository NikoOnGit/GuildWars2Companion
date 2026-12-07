import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:guildwars2_companion/features/meta_event/models/meta_event.dart';
import 'package:guildwars2_companion/features/meta_event/repositories/event.dart';
import 'package:meta/meta.dart';

part 'event_event.dart';
part 'event_state.dart';

class MetaEventBloc extends Bloc<MetaEventEvent, MetaEventState> {
  final MetaEventRepository eventRepository;

  MetaEventBloc({required this.eventRepository})
    : super(LoadingMetaEventsState()) {
    on<LoadMetaEventsEvent>(
      _load,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  Future<void> _load(
    LoadMetaEventsEvent event,
    Emitter<MetaEventState> emit,
  ) async {
    try {
      emit(LoadingMetaEventsState());

      emit(
        LoadedMetaEventsState(events: await eventRepository.getMetaEvents()),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ErrorMetaEventsState());
    }
  }
}

import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/repositories/build.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/repositories/character.dart';

part 'character_event.dart';
part 'character_state.dart';

class CharacterBloc extends Bloc<CharacterEvent, CharacterState> {
  final BuildRepository buildRepository;
  final CharacterRepository characterRepository;
  List<Character>? _characters;

  CharacterBloc({
    required this.buildRepository,
    required this.characterRepository,
  }) : super(LoadingCharactersState()) {
    on<CharacterEvent>(
      _onEvent,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  Future<void> _onEvent(
    CharacterEvent event,
    Emitter<CharacterState> emit,
  ) async {
    if (event is LoadCharactersEvent) {
      await _loadCharacters(emit);
    } else if (event is LoadCharacterDetailsEvent) {
      await _loadCharacterDetails(emit);
    } else if (event is RefreshCharacterDetailsEvent) {
      await _refreshCharacterDetails(emit);
    }
  }

  Future<void> _loadCharacters(Emitter<CharacterState> emit) async {
    _characters = null;
    emit(LoadingCharactersState());
    try {
      final characters = await characterRepository.getCharacters();
      _characters = characters;
      emit(LoadedCharactersState(characters));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ErrorCharactersState());
    }
  }

  Future<void> _loadCharacterDetails(Emitter<CharacterState> emit) async {
    final characters = _characters;
    if (characters == null) {
      emit(ErrorCharactersState());
      return;
    }
    emit(LoadedCharactersState(characters, detailsLoading: true));
    try {
      await _fillDetails(characters);
      emit(LoadedCharactersState(characters, detailsLoaded: true));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(LoadedCharactersState(characters, detailsError: true));
    }
  }

  Future<void> _refreshCharacterDetails(Emitter<CharacterState> emit) async {
    _characters = null;
    emit(LoadingCharactersState());
    try {
      final characters = await characterRepository.getCharacters();
      _characters = characters;
      await _fillDetails(characters);
      emit(LoadedCharactersState(characters, detailsLoaded: true));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ErrorCharactersState());
    }
  }

  Future<void> _fillDetails(List<Character> characters) async {
    await characterRepository.getCharacterItems(characters);
    final builds = characters
        .expand((character) => character.buildTabs)
        .map((tab) => tab.build)
        .whereType<Build>()
        .toList();
    await buildRepository.fillBuildInformation(builds);
  }
}

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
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
    final previous = state;
    final alreadyLoaded =
        previous is LoadedCharactersState && previous.detailsLoaded;
    final itemsLoaded =
        !alreadyLoaded &&
        previous is LoadedCharactersState &&
        previous.itemsLoaded;
    final buildsLoaded =
        !alreadyLoaded &&
        previous is LoadedCharactersState &&
        previous.buildsLoaded;
    emit(
      LoadedCharactersState(
        characters,
        detailsLoading: true,
        itemsLoaded: itemsLoaded,
        buildsLoaded: buildsLoaded,
      ),
    );
    try {
      final builds = characters
          .expand((character) => character.buildTabs)
          .map((tab) => tab.build)
          .whereType<Build>()
          .toList();
      final results = await Future.wait([
        itemsLoaded
            ? Future.value(true)
            : _loadDetailSection(
                'equipment and inventory',
                () => characterRepository.getCharacterItems(characters),
              ),
        buildsLoaded
            ? Future.value(true)
            : _loadDetailSection(
                'builds',
                () => buildRepository.fillAvailableBuildInformation(builds),
              ),
      ]);
      emit(
        LoadedCharactersState(
          characters,
          itemsLoaded: results[0],
          buildsLoaded: results[1],
          itemsError: !results[0],
          buildsError: !results[1],
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(
        LoadedCharactersState(
          characters,
          itemsLoaded: itemsLoaded,
          buildsLoaded: buildsLoaded,
          itemsError: !itemsLoaded,
          buildsError: !buildsLoaded,
        ),
      );
    }
  }

  Future<void> _refreshCharacterDetails(Emitter<CharacterState> emit) async {
    _characters = null;
    emit(LoadingCharactersState());
    try {
      final characters = await characterRepository.getCharacters();
      _characters = characters;
      emit(LoadedCharactersState(characters));
      await _loadCharacterDetails(emit);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ErrorCharactersState());
    }
  }

  Future<bool> _loadDetailSection(
    String section,
    Future<void> Function() load,
  ) async {
    try {
      await load();
      return true;
    } on DioException catch (error, stackTrace) {
      if (error.type == DioExceptionType.cancel ||
          error.type == DioExceptionType.unknown)
        rethrow;
      debugPrint('Character $section unavailable: ${error.type.name}');
      addError(error, stackTrace);
    } on TypeError catch (error, stackTrace) {
      debugPrint('Invalid character $section: $error');
      addError(error, stackTrace);
    } on FormatException catch (error, stackTrace) {
      debugPrint('Invalid character $section: ${error.message}');
      addError(error, stackTrace);
    } on StateError catch (error, stackTrace) {
      debugPrint('Character $section unavailable: ${error.message}');
      addError(error, stackTrace);
    } on Exception catch (error, stackTrace) {
      debugPrint('Character $section unavailable: ${error.runtimeType}');
      addError(error, stackTrace);
    }
    return false;
  }
}

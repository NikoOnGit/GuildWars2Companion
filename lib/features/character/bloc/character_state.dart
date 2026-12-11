part of 'character_bloc.dart';

@immutable
abstract class CharacterState {}

class LoadingCharactersState extends CharacterState {}

enum CharacterDetailsSection { items, builds }

class LoadedCharactersState extends CharacterState {
  final List<Character> characters;

  final bool detailsLoading;
  final bool itemsLoaded;
  final bool buildsLoaded;
  final bool itemsError;
  final bool buildsError;
  bool get detailsLoaded => itemsLoaded && buildsLoaded;
  bool get detailsError => itemsError || buildsError;

  LoadedCharactersState(
    this.characters, {
    this.detailsLoading = false,
    this.itemsLoaded = false,
    this.buildsLoaded = false,
    this.itemsError = false,
    this.buildsError = false,
  });
}

class ErrorCharactersState extends CharacterState {}

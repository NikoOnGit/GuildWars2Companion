part of 'configuration_bloc.dart';

@immutable
abstract class ConfigurationEvent {}

class ChangeThemeEvent extends ConfigurationEvent {
  final ThemeMode theme;

  ChangeThemeEvent({required this.theme});
}

class ChangeLanguageEvent extends ConfigurationEvent {
  final String language;

  ChangeLanguageEvent({required this.language});
}

class ChangeTimeNotationEvent extends ConfigurationEvent {
  final bool notation24Hours;

  ChangeTimeNotationEvent({required this.notation24Hours});
}

import 'package:bloc/bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/configuration/models/configuration.dart';
import 'package:guildwars2_companion/features/configuration/repositories/configuration.dart';

part 'configuration_event.dart';
part 'configuration_state.dart';

class ConfigurationBloc extends Bloc<ConfigurationEvent, ConfigurationState> {
  final ConfigurationRepository configurationRepository;

  ConfigurationBloc({required this.configurationRepository})
    : super(
        ConfigurationState(
          configuration: configurationRepository.getConfiguration(),
        ),
      ) {
    on<ChangeThemeEvent>((event, emit) async {
      await configurationRepository.changeTheme(event.theme);
      emit(getConfiguration());
    });
    on<ChangeLanguageEvent>((event, emit) async {
      await configurationRepository.changeLanguage(event.language);
      emit(getConfiguration());
    });
    on<ChangeTimeNotationEvent>((event, emit) async {
      await configurationRepository.changeTimeNotation(event.notation24Hours);
      emit(getConfiguration());
    });
  }

  ConfigurationState getConfiguration() {
    return ConfigurationState(
      configuration: configurationRepository.getConfiguration(),
    );
  }
}

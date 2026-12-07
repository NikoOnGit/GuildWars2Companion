import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/configuration/repositories/configuration.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'configuration events update settings and emit the current state',
    () async {
      SharedPreferences.setMockInitialValues({});
      final service = ConfigurationService();
      await service.loadConfiguration();
      final bloc = ConfigurationBloc(
        configurationRepository: ConfigurationRepository(
          configurationService: service,
        ),
      );
      addTearDown(bloc.close);

      final themeUpdate = bloc.stream.firstWhere(
        (state) => state.configuration.themeMode == ThemeMode.dark,
      );
      bloc.add(ChangeThemeEvent(theme: ThemeMode.dark));
      expect((await themeUpdate).configuration.themeMode, ThemeMode.dark);

      final languageUpdate = bloc.stream.firstWhere(
        (state) => state.configuration.language == 'fr',
      );
      bloc.add(ChangeLanguageEvent(language: 'fr'));
      expect((await languageUpdate).configuration.language, 'fr');

      final timeNotationUpdate = bloc.stream.firstWhere(
        (state) => !state.configuration.timeNotation24Hours,
      );
      bloc.add(ChangeTimeNotationEvent(notation24Hours: false));
      expect(
        (await timeNotationUpdate).configuration.timeNotation24Hours,
        isFalse,
      );
    },
  );
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/configuration/pages/language.dart';
import 'package:guildwars2_companion/features/configuration/pages/theme.dart';
import 'package:guildwars2_companion/features/configuration/repositories/configuration.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('settings follow the saved language and update on change', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'configuration_lang': 'de'});
    final service = ConfigurationService();
    await service.loadConfiguration();
    final bloc = ConfigurationBloc(
      configurationRepository: ConfigurationRepository(
        configurationService: service,
      ),
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: BlocBuilder<ConfigurationBloc, ConfigurationState>(
          builder: (context, state) => MaterialApp(
            locale: Locale(state.configuration.language),
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              ...AppLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: ThemeConfigurationPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Design'), findsOneWidget);
    expect(find.text('Hell'), findsOneWidget);

    bloc.add(ChangeLanguageEvent(language: 'fr'));
    await tester.pumpAndSettle();
    expect(find.text('Thème'), findsOneWidget);
    expect(find.text('Clair'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('configuration_lang'),
      'fr',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('language options disclose incomplete app translations', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final service = ConfigurationService();
    await service.loadConfiguration();
    final bloc = ConfigurationBloc(
      configurationRepository: ConfigurationRepository(
        configurationService: service,
      ),
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: LanguageConfigurationPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Algunos textos siguen en inglés'),
      findsOneWidget,
    );
    expect(find.text('Deutsch'), findsOneWidget);
    expect(find.text('中文'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('all supported locales provide translated shell strings', () {
    for (final entry in {
      'en': 'Home',
      'de': 'Start',
      'es': 'Inicio',
      'fr': 'Accueil',
      'zh': '主页',
    }.entries) {
      final strings = lookupAppLocalizations(Locale(entry.key));
      expect(strings.home, entry.value);
      expect(strings.reviewOnStore('Store'), contains('Store'));
      expect(strings.versionBuild('1', '2'), contains('1'));
      expect(strings.versionBuild('1', '2'), contains('2'));
    }
  });
}

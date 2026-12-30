import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/widgets/info_box.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/configuration/pages/language.dart';
import 'package:guildwars2_companion/features/configuration/pages/faq.dart';
import 'package:guildwars2_companion/features/configuration/pages/caching.dart';
import 'package:guildwars2_companion/features/achievement/repositories/achievement.dart';
import 'package:guildwars2_companion/features/build/repositories/build.dart';
import 'package:guildwars2_companion/features/item/repositories/item.dart';
import 'package:guildwars2_companion/features/configuration/pages/theme.dart';
import 'package:guildwars2_companion/features/configuration/repositories/configuration.dart';
import 'package:guildwars2_companion/features/configuration/services/configuration.dart';
import 'package:guildwars2_companion/features/dungeon/widgets/button.dart';
import 'package:guildwars2_companion/features/meta_event/widgets/button.dart';
import 'package:guildwars2_companion/features/raid/widgets/button.dart';
import 'package:guildwars2_companion/features/world_boss/widgets/button.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AchievementCache extends Fake implements AchievementRepository {
  int clears = 0;
  @override
  Future<int> getCachedAchievementsCount() async => 5;
  @override
  Future<void> clearCache() async {
    clears++;
  }
}

class _ItemCache extends Fake implements ItemRepository {
  int clears = 0;
  @override
  Future<int> getCachedItemsCount() async => 6;
  @override
  Future<int> getCachedSkinsCount() async => 7;
  @override
  Future<int> getCachedMinisCount() async => 8;
  @override
  Future<void> clearCache() async {
    clears++;
  }
}

class _BuildCache extends Fake implements BuildRepository {
  int clears = 0;
  @override
  Future<int> getCachedSkillsCount() async => 9;
  @override
  Future<int> getCachedTraitsCount() async => 10;
  @override
  Future<void> clearCache() async {
    clears++;
  }
}

void main() {
  testWidgets('French cache dialog preserves confirmation behavior', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final achievement = _AchievementCache();
    final item = _ItemCache();
    final build = _BuildCache();
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AchievementRepository>.value(value: achievement),
          RepositoryProvider<ItemRepository>.value(value: item),
          RepositoryProvider<BuildRepository>.value(value: build),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: CachingConfigurationPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Succès en cache'), findsOneWidget);
    await tester.tap(find.text('Vider le cache'));
    await tester.pumpAndSettle();
    expect(find.text('Voulez-vous vraiment vider le cache ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect([achievement.clears, item.clears, build.clears], [0, 0, 0]);
    await tester.tap(find.text('Vider le cache'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vider le cache').last);
    await tester.pumpAndSettle();
    expect([achievement.clears, item.clears, build.clears], [1, 1, 1]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FAQ content follows the selected language', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final language in ['en', 'de', 'es', 'fr', 'zh']) {
      final strings = lookupAppLocalizations(Locale(language));
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: FaqPage(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(strings.faq), findsOneWidget);
      expect(find.text(strings.faqProgressQuestion), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(strings.faqProgressAnswer),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(strings.faqProgressAnswer), findsOneWidget);
      expect(tester.takeException(), isNull, reason: language);
    }
  });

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

  test('character playtime preserves zero and pluralizes hours', () {
    final english = lookupAppLocalizations(const Locale('en'));
    final french = lookupAppLocalizations(const Locale('fr'));
    expect(english.characterPlaytime(1), '1 hour of playtime');
    expect(english.characterPlaytime(2), '2 hours of playtime');
    expect(french.characterPlaytime(0), '0 heure de jeu');
    expect(french.characterPlaytime(2), '2 heures de jeu');
  });

  test('trading quantities can be reordered by locale', () {
    final english = lookupAppLocalizations(const Locale('en'));
    final chinese = lookupAppLocalizations(const Locale('zh'));
    expect(english.quantityOrdered('12'), '12 Ordered');
    expect(chinese.quantityOrdered('12'), '求购 12');
  });

  testWidgets('home feature links show translated labels', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          ...AppLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListView(
            children: [
              WorldBossButton(hasPermission: true),
              MetaEventButton(),
              RaidButton(hasPermission: true),
              DungeonButton(hasPermission: true),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Boss mondiaux'), findsOneWidget);
    expect(find.text('Méta-événements'), findsOneWidget);
    expect(find.text('Raids'), findsOneWidget);
    expect(find.text('Donjons'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('translated home statistics fit their existing cards', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final language in ['en', 'de', 'es', 'fr', 'zh']) {
      final strings = lookupAppLocalizations(Locale(language));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                CompanionInfoBox(header: strings.playtime, loading: false),
                CompanionInfoBox(header: strings.masteryLevel, loading: false),
                CompanionInfoBox(header: strings.achievements, loading: false),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: language);
    }
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/info_box.dart';
import 'package:guildwars2_companion/factory.dart';
import 'package:guildwars2_companion/features/account/models/token_info.dart';
import 'package:guildwars2_companion/features/account/models/account.dart';
import 'package:guildwars2_companion/features/account/services/account.dart';
import 'package:guildwars2_companion/features/account/services/token.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/models/profession.dart';
import 'package:guildwars2_companion/features/character/models/title.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/wallet/models/wallet.dart';
import 'package:guildwars2_companion/features/wallet/services/wallet.dart';
import 'support/account_fixture.dart';
import 'package:guildwars2_companion/main.dart';

import 'mocks/factory.dart';

class _TokenService extends Fake implements TokenService {
  @override
  Future<bool> tokenPresent() async => true;

  @override
  Future<String?> getToken() async => 'test-token';

  @override
  Future<bool> setToken(String token) async => true;
}

class _AccountService extends Fake implements AccountService {
  late List<String> permissions;

  @override
  Future<Account> getAccount(String token) async =>
      createTestAccount(name: 'Unit Test Account');

  @override
  Future<TokenInfo> getTokenInfo(String token) async =>
      TokenInfo(permissions: permissions);
}

class _CharacterService extends Fake implements CharacterService {
  @override
  Future<List<Character>> getCharacters() async => [
    Character(
      name: 'Unit Test Character',
      level: 80,
      race: 'Asura',
      gender: 'Female',
      profession: 'Guardian',
      age: 10000,
      created: '2020-01-01T00:00:00Z',
      deaths: 0,
      title: 0,
    ),
  ];

  @override
  Future<List<Profession>> getProfessions() async =>
      [Profession(id: 'Guardian', name: 'Guardian')];

  @override
  Future<List<AccountTitle>> getTitles({bool forceRefresh = false}) async => [];
}

class _WalletService extends Fake implements WalletService {
  @override
  Future<CurrencyCatalog> getCurrency() async =>
      CurrencyCatalog(currencies: []);

  @override
  Future<List<WalletEntry>> getWallet() async => [];
}

main() {
  group('Token Permissions', () {
    late CompanionFactory companionFactory;
    late _AccountService accountService;

    setUp(() async {
      companionFactory = MockCompanionFactory();
      await companionFactory.initializeServices();

      companionFactory.configurationService.themeMode = ThemeMode.dark;
      accountService = _AccountService();
      companionFactory.accountService = accountService;
      companionFactory.tokenService = _TokenService();
      companionFactory.characterService = _CharacterService();
      companionFactory.walletService = _WalletService();
    });

    testWidgets('All permissions', (WidgetTester tester) async {
      accountService.permissions = [
            'account',
            'builds',
            'characters',
            'guilds',
            'inventories',
            'progression',
            'pvp',
            'tradingpost',
            'unlocks',
            'wallet',
          ];

      await tester.pumpWidget(
        GuildWars2Companion(
          companionFactory: companionFactory,
        ),
      );

      await tester.pumpAndSettle();

      expect(find.widgetWithText(CompanionInfoBox, 'Playtime'), findsOneWidget);
      expect(
        find.widgetWithText(CompanionInfoBox, 'Mastery level'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(CompanionInfoBox, 'Achievements'),
        findsOneWidget,
      );

      expect(find.widgetWithText(CompanionButton, 'Wallet'), findsOneWidget);
      expect(
        find.widgetWithText(CompanionButton, 'World bosses'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(CompanionButton, 'Meta Events'),
        findsOneWidget,
      );

      await tester.drag(
        find.widgetWithText(ListView, 'Meta Events'),
        Offset(0.0, -500),
      );

      await tester.pumpAndSettle();

      expect(find.widgetWithText(CompanionButton, 'PvP'), findsOneWidget);
      expect(find.widgetWithText(CompanionButton, 'Raids'), findsOneWidget);
      expect(find.widgetWithText(CompanionButton, 'Dungeons'), findsOneWidget);

      expect(find.byKey(Key('Icon_Home_Active')), findsOneWidget);
      expect(find.byKey(Key('Icon_Characters')), findsOneWidget);
      expect(find.byKey(Key('Icon_Bank')), findsOneWidget);
      expect(find.byKey(Key('Icon_Trading')), findsOneWidget);
      expect(find.byKey(Key('Icon_Progression')), findsOneWidget);

      await tester.tap(find.byKey(Key('Icon_Characters')));

      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(CompanionButton, 'Unit Test Character'),
        findsOneWidget,
      );

      await tester.tap(
        find.widgetWithText(CompanionButton, 'Unit Test Character'),
      );

      await tester.pumpAndSettle();

      expect(find.widgetWithText(CompanionButton, 'Equipment'), findsOneWidget);
      expect(find.widgetWithText(CompanionButton, 'Inventory'), findsOneWidget);
    });

    testWidgets('No builds & inventory', (WidgetTester tester) async {
      accountService.permissions = [
            'account',
            'characters',
            'guilds',
            'progression',
            'pvp',
            'tradingpost',
            'unlocks',
            'wallet',
          ];

      await tester.pumpWidget(
        GuildWars2Companion(
          companionFactory: companionFactory,
        ),
      );

      await tester.pumpAndSettle();

      expect(find.widgetWithText(CompanionInfoBox, 'Playtime'), findsOneWidget);
      expect(
        find.widgetWithText(CompanionInfoBox, 'Mastery level'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(CompanionInfoBox, 'Achievements'),
        findsOneWidget,
      );

      expect(find.widgetWithText(CompanionButton, 'Wallet'), findsOneWidget);
      expect(
        find.widgetWithText(CompanionButton, 'World bosses'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(CompanionButton, 'Meta Events'),
        findsOneWidget,
      );

      await tester.drag(
        find.widgetWithText(ListView, 'Meta Events'),
        Offset(0.0, -500),
      );

      await tester.pumpAndSettle();

      expect(find.widgetWithText(CompanionButton, 'PvP'), findsOneWidget);
      expect(find.widgetWithText(CompanionButton, 'Raids'), findsOneWidget);
      expect(find.widgetWithText(CompanionButton, 'Dungeons'), findsOneWidget);

      expect(find.byKey(Key('Icon_Home_Active')), findsOneWidget);
      expect(find.byKey(Key('Icon_Characters')), findsOneWidget);
      expect(find.byKey(Key('Icon_Bank')), findsNothing);
      expect(find.byKey(Key('Icon_Trading')), findsOneWidget);
      expect(find.byKey(Key('Icon_Progression')), findsOneWidget);

      await tester.tap(find.byKey(Key('Icon_Characters')));

      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(CompanionButton, 'Unit Test Character'),
        findsOneWidget,
      );

      await tester.tap(
        find.widgetWithText(CompanionButton, 'Unit Test Character'),
      );

      await tester.pumpAndSettle();

      expect(find.widgetWithText(CompanionButton, 'Equipment'), findsNothing);
      expect(find.widgetWithText(CompanionButton, 'Inventory'), findsNothing);
    });

    testWidgets('No permissions', (WidgetTester tester) async {
      accountService.permissions = ['account'];

      await tester.pumpWidget(
        GuildWars2Companion(
          companionFactory: companionFactory,
        ),
      );

      await tester.pumpAndSettle();

      expect(find.widgetWithText(CompanionInfoBox, 'Playtime'), findsOneWidget);
      expect(
        find.widgetWithText(CompanionInfoBox, 'Mastery level'),
        findsNothing,
      );
      expect(
        find.widgetWithText(CompanionInfoBox, 'Achievements'),
        findsNothing,
      );

      expect(find.widgetWithText(CompanionButton, 'Wallet'), findsNothing);
      expect(
        find.widgetWithText(CompanionButton, 'World bosses'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(CompanionButton, 'Meta Events'),
        findsOneWidget,
      );

      await tester.drag(
        find.widgetWithText(ListView, 'Meta Events'),
        Offset(0.0, -500),
      );

      await tester.pumpAndSettle();

      expect(find.widgetWithText(CompanionButton, 'PvP'), findsNothing);
      expect(find.widgetWithText(CompanionButton, 'Raids'), findsOneWidget);
      expect(find.widgetWithText(CompanionButton, 'Dungeons'), findsOneWidget);

      expect(find.byKey(Key('Icon_Home_Active')), findsOneWidget);
      expect(find.byKey(Key('Icon_Characters')), findsNothing);
      expect(find.byKey(Key('Icon_Bank')), findsNothing);
      expect(find.byKey(Key('Icon_Trading')), findsNothing);
      expect(find.byKey(Key('Icon_Progression')), findsOneWidget);
    });
  });
}

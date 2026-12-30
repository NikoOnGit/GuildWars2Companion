import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/models/account.dart';
import 'package:guildwars2_companion/features/account/models/token_entry.dart';
import 'package:guildwars2_companion/features/account/pages/qr_code.dart';
import 'package:guildwars2_companion/features/account/pages/token.dart';
import 'package:guildwars2_companion/features/account/repositories/account.dart';
import 'package:guildwars2_companion/features/account/services/account.dart';
import 'package:guildwars2_companion/features/account/services/token.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'support/account_fixture.dart';
import 'support/fake_mobile_scanner_platform.dart';

class _AccountRepository extends AccountRepository {
  final requested = <String>[];
  final saved = <TokenEntry>[];
  final tokens = <TokenEntry>[];

  _AccountRepository()
    : super(
        accountService: AccountService(dio: Dio()),
        tokenService: TokenService(),
      );

  @override
  Future<bool> tokenPresent() async => false;

  @override
  Future<List<TokenEntry>> getTokens() async => tokens;

  @override
  Future<Account> getAccount(String token) async {
    requested.add(token);
    return createTestAccount();
  }

  @override
  Future<void> addToken(TokenEntry token) async {
    saved.add(token);
  }
}

void main() {
  testWidgets('French account menu and key guidance are localized', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final bloc = AccountBloc(accountRepository: _AccountRepository());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider<AccountBloc>.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.2),
            ),
            child: child!,
          ),
          home: TokenPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Aucune clé API trouvée'), findsOneWidget);
    await tester.tap(find.byType(AnimatedIcon));
    await tester.pumpAndSettle();
    expect(find.text('Saisir une clé API en texte'), findsOneWidget);
    await tester.tap(find.text('Comment obtenir une clé API ?'));
    await tester.pumpAndSettle();
    expect(find.text('Instructions'), findsOneWidget);
    expect(find.textContaining('clé API personnelle'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('menu retains all actions and adds a manually entered key', (
    tester,
  ) async {
    final repository = _AccountRepository();
    final bloc = AccountBloc(accountRepository: repository);
    await tester.pumpWidget(
      BlocProvider<AccountBloc>.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: TokenPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AnimatedIcon));
    await tester.pumpAndSettle();
    expect(find.text('Enter Api Key by Qr Code'), findsOneWidget);
    expect(find.text('Enter Api Key by text'), findsOneWidget);
    expect(find.text('How do I get an Api Key?'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Enter Api Key by text'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'test-token');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(repository.requested, ['test-token']);
    expect(repository.saved.single.token, 'test-token');
    await tester.pumpWidget(const SizedBox());
    bloc.close();
    await tester.pump();
  });

  testWidgets('QR action opens the scanner', (tester) async {
    final previousPlatform = MobileScannerPlatform.instance;
    MobileScannerPlatform.instance = FakeMobileScannerPlatform();
    addTearDown(() => MobileScannerPlatform.instance = previousPlatform);

    final bloc = AccountBloc(accountRepository: _AccountRepository());
    await tester.pumpWidget(
      BlocProvider<AccountBloc>.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: TokenPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AnimatedIcon));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enter Api Key by Qr Code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(QrCodePage), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    bloc.close();
    await tester.pump();
  });

  testWidgets('a saved key with an invalid date remains visible', (
    tester,
  ) async {
    final repository = _AccountRepository()
      ..tokens.add(
        TokenEntry(id: 1, name: 'Account', date: 'invalid', token: 'test'),
      );
    final bloc = AccountBloc(accountRepository: repository);
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: TokenPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Date unavailable'), findsOneWidget);
  });
}

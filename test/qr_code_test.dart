import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/exceptions/api.dart';
import 'package:guildwars2_companion/features/account/models/account.dart';
import 'package:guildwars2_companion/features/account/models/token_entry.dart';
import 'package:guildwars2_companion/features/account/pages/qr_code.dart';
import 'package:guildwars2_companion/features/account/repositories/account.dart';
import 'package:guildwars2_companion/features/account/services/account.dart';
import 'package:guildwars2_companion/features/account/services/token.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'support/account_fixture.dart';
import 'support/fake_mobile_scanner_platform.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class _Repository extends AccountRepository {
  final requested = <String>[];
  final responses = <Completer<Account>>[];
  final saved = <TokenEntry>[];

  _Repository()
    : super(
        accountService: AccountService(dio: Dio()),
        tokenService: TokenService(),
      );

  @override
  Future<bool> tokenPresent() async => false;

  @override
  Future<List<TokenEntry>> getTokens() async => [];

  @override
  Future<Account> getAccount(String token) {
    requested.add(token);
    final response = Completer<Account>();
    responses.add(response);
    return response.future;
  }

  @override
  Future<void> addToken(TokenEntry token) async {
    saved.add(token);
  }
}

void main() {
  testWidgets('French scanner localizes API errors and preserves API details', (
    tester,
  ) async {
    final previousPlatform = MobileScannerPlatform.instance;
    final scanner = FakeMobileScannerPlatform();
    MobileScannerPlatform.instance = scanner;
    addTearDown(() async {
      await scanner.dispose();
      MobileScannerPlatform.instance = previousPlatform;
    });
    final repository = _Repository();
    final bloc = AccountBloc(accountRepository: repository);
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
          home: QrCodePage(),
        ),
      ),
    );
    await tester.pump();
    scanner.scan('test-token');
    await tester.pump();
    repository.responses.single.completeError(ApiException('missing scope'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Erreur API : missing scope'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('accepts barcode payloads once and ignores scans while loading', (
    tester,
  ) async {
    final previousPlatform = MobileScannerPlatform.instance;
    final scanner = FakeMobileScannerPlatform();
    MobileScannerPlatform.instance = scanner;
    addTearDown(() async {
      await scanner.dispose();
      MobileScannerPlatform.instance = previousPlatform;
    });

    final repository = _Repository();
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
          home: QrCodePage(),
        ),
      ),
    );
    await tester.pump();

    scanner.scan('');
    scanner.scan('not-a-qr-code', format: BarcodeFormat.code128);
    scanner.scan('test-token-one');
    scanner.scan('test-token-two');
    await tester.pump();
    expect(repository.requested, ['test-token-one']);

    scanner.scan('test-token-two');
    await tester.pump();
    expect(repository.requested, ['test-token-one']);

    repository.responses.first.completeError(Exception('invalid token'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Network error'), findsOneWidget);

    scanner.scan('test-token-one');
    await tester.pump();
    expect(repository.requested, ['test-token-one']);

    scanner.scan('test-token-two');
    await tester.pump();
    expect(repository.requested, ['test-token-one', 'test-token-two']);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(find.byType(MobileScanner), findsNothing);
    repository.responses.last.completeError(Exception('invalid token'));
    await tester.pump();
    bloc.close();
    await tester.pump();
  });

  testWidgets('closes the scanner after successfully adding a token', (
    tester,
  ) async {
    final previousPlatform = MobileScannerPlatform.instance;
    final scanner = FakeMobileScannerPlatform();
    MobileScannerPlatform.instance = scanner;
    addTearDown(() async {
      await scanner.dispose();
      MobileScannerPlatform.instance = previousPlatform;
    });

    final repository = _Repository();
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
          home: const Scaffold(body: Text('Accounts')),
        ),
      ),
    );
    await tester.pump();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(MaterialPageRoute(builder: (_) => QrCodePage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    scanner.scan('test-token');
    await tester.pump();
    repository.responses.single.complete(createTestAccount());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(repository.saved.single.token, 'test-token');
    expect(
      bloc.state,
      isA<UnauthenticatedState>().having(
        (state) => state.tokenAdded,
        'tokenAdded',
        isTrue,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(QrCodePage), findsNothing);
    expect(find.text('Accounts'), findsOneWidget);
    await tester.pump();
    expect(find.byType(MobileScanner), findsNothing);
    await tester.pumpWidget(const SizedBox());
    bloc.close();
    await tester.pump();
  });
}

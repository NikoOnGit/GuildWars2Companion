import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/exceptions/api.dart';
import 'package:guildwars2_companion/features/account/models/account.dart';
import 'package:guildwars2_companion/features/account/models/token_entry.dart';
import 'package:guildwars2_companion/features/account/models/token_info.dart';
import 'package:guildwars2_companion/features/account/services/account.dart';
import 'package:guildwars2_companion/features/account/services/token.dart';
import 'package:guildwars2_companion/features/account/repositories/account.dart';
import 'package:guildwars2_companion/features/configuration/bloc/configuration_bloc.dart';
import 'package:guildwars2_companion/features/event/bloc/notification_bloc.dart';
import 'package:guildwars2_companion/features/event/models/notification.dart';
import 'package:guildwars2_companion/features/event/services/notification.dart';
import 'package:guildwars2_companion/features/pvp/bloc/pvp_bloc.dart';
import 'package:guildwars2_companion/features/tabs/bloc/tab_bloc.dart';
import 'package:guildwars2_companion/features/tabs/pages/tab.dart';
import 'package:guildwars2_companion/features/wallet/bloc/bloc.dart';
import 'package:guildwars2_companion/features/wallet/models/currency.dart';
import 'package:guildwars2_companion/features/wallet/models/wallet.dart';
import 'package:guildwars2_companion/features/wallet/services/wallet.dart';
import 'package:guildwars2_companion/main.dart';

import 'mocks/factory.dart';
import 'support/account_fixture.dart';

class _Tokens extends Fake implements TokenService {
  String? current;
  bool saveSucceeds = true;
  bool removeSucceeds = true;
  final writes = <String>[];
  Completer<void>? pendingRemoval;
  final removalStarted = Completer<void>();

  @override
  Future<bool> tokenPresent() async => current != null;

  @override
  Future<String?> getToken() async => current;

  @override
  Future<bool> setToken(String token) async {
    if (saveSucceeds) {
      writes.add(token);
      current = token;
    }
    return saveSucceeds;
  }

  @override
  Future<bool> removeToken() async {
    if (!removalStarted.isCompleted) removalStarted.complete();
    await pendingRemoval?.future;
    if (removeSucceeds) current = null;
    return removeSucceeds;
  }
}

class _Accounts extends Fake implements AccountService {
  final entries = [
    for (final (index, token) in ['first', 'restricted', 'second'].indexed)
      TokenEntry(
        id: index + 1,
        name: '$token account',
        date: '2022-01-01T00:00:00Z',
        token: token,
      ),
  ];
  bool failLoading = false;
  Object? accountError;
  Completer<Account>? pendingAccount;
  final accountRequested = Completer<void>();

  @override
  Future<List<TokenEntry>> getTokens() async {
    if (failLoading) throw StateError('Saved accounts unavailable');
    return List.of(entries);
  }

  @override
  Future<TokenInfo> getTokenInfo(String token) async => TokenInfo(
    permissions: [
      'account',
      if (token != 'restricted') 'wallet',
      if (token == 'first') 'characters',
    ],
  );

  @override
  Future<Account> getAccount(String token) async {
    if (!accountRequested.isCompleted) accountRequested.complete();
    final error = accountError;
    if (error != null) throw error;
    return pendingAccount?.future ??
        Future.value(
          createTestAccount(
            id: token == 'restricted' ? 'first' : token,
            name: '$token account',
          ),
        );
  }

  @override
  Future<void> addToken(TokenEntry entry) async => entries.add(entry);
}

class _Notifications extends Fake implements NotificationService {
  @override
  List<ScheduledNotification> getScheduledNotifications() => [];
}

class _Wallet extends Fake implements WalletService {
  final _Tokens tokens;
  Completer<List<WalletEntry>>? pending;
  final reloadStarted = Completer<void>();

  _Wallet(this.tokens);

  @override
  Future<CurrencyCatalog> getCurrency() async => CurrencyCatalog(
    currencies: [
      Currency(
        id: 42,
        name: 'Fixture currency',
        description: '',
        order: 0,
        icon: '',
      ),
    ],
  );

  @override
  Future<List<WalletEntry>> getWallet() async {
    final request = pending;
    if (request != null) {
      reloadStarted.complete();
      return request.future;
    }
    return [WalletEntry(id: 42, value: tokens.current == 'first' ? 11 : 22)];
  }
}

Future<T> _dispatch<T extends AccountState>(
  AccountBloc bloc,
  AccountEvent event,
) {
  final result = bloc.stream.firstWhere((state) => state is T);
  bloc.add(event);
  return result.then((state) => state as T);
}

void main() {
  late _Tokens tokens;
  late _Accounts accounts;

  setUp(() {
    tokens = _Tokens();
    accounts = _Accounts();
  });

  AccountBloc createBloc() {
    final bloc = AccountBloc(
      accountRepository: AccountRepository(
        accountService: accounts,
        tokenService: tokens,
      ),
    );
    addTearDown(bloc.close);
    return bloc;
  }

  test('activates a key only after account validation completes', () async {
    final bloc = createBloc();
    await bloc.stream.firstWhere((state) => state is UnauthenticatedState);
    accounts.pendingAccount = Completer<Account>();
    final authenticated = _dispatch<AuthenticatedState>(
      bloc,
      AuthenticateEvent('first'),
    );
    await accounts.accountRequested.future;
    expect(tokens.current, isNull);
    expect(tokens.writes, isEmpty);
    accounts.pendingAccount!.complete(createTestAccount(id: 'first'));
    expect((await authenticated).account.id, 'first');
    expect(tokens.current, 'first');
  });

  test('failed account validation never selects the candidate key', () async {
    final bloc = createBloc();
    await bloc.stream.firstWhere((state) => state is UnauthenticatedState);
    accounts.accountError = ApiException('requires scope account');
    final failed = await _dispatch<UnauthenticatedState>(
      bloc,
      AuthenticateEvent('first'),
    );
    expect(failed.message, contains('requires scope account'));
    expect(tokens.writes, isEmpty);
    expect(tokens.current, isNull);
    expect(failed.tokens, hasLength(3));
    accounts.accountError = null;
    await _dispatch<AuthenticatedState>(bloc, AuthenticateEvent('first'));
    expect(tokens.current, 'first');
  });

  test('adding a saved key does not select it', () async {
    final bloc = createBloc();
    await bloc.stream.firstWhere((state) => state is UnauthenticatedState);
    final added = await _dispatch<UnauthenticatedState>(
      bloc,
      AddTokenEvent('additional'),
    );
    expect(added.tokenAdded, isTrue);
    expect(added.tokens.last.token, 'additional');
    expect(tokens.current, isNull);
    expect(tokens.writes, isEmpty);
  });

  test('failed key persistence is retryable and never authenticates', () async {
    final bloc = createBloc();
    await bloc.stream.firstWhere((state) => state is UnauthenticatedState);
    tokens.saveSucceeds = false;
    final failed = await _dispatch<ErrorAccountState>(
      bloc,
      AuthenticateEvent('first'),
    );
    expect(tokens.current, isNull);
    tokens.saveSucceeds = true;
    await _dispatch<AuthenticatedState>(bloc, failed.retryEvent);
    expect(tokens.current, 'first');
  });

  test(
    'setup, delayed logout and login execute in one ordered queue',
    () async {
      tokens.current = 'first';
      accounts.pendingAccount = Completer<Account>();
      tokens.pendingRemoval = Completer<void>();
      final bloc = createBloc();
      await accounts.accountRequested.future;
      final authenticated = bloc.stream.firstWhere(
        (state) => state is AuthenticatedState && state.account.id == 'second',
      );
      bloc.add(UnauthenticateEvent());
      bloc.add(AuthenticateEvent('second'));
      final firstAccount = accounts.pendingAccount!;
      accounts.pendingAccount = null;
      firstAccount.complete(createTestAccount(id: 'first'));
      await tokens.removalStarted.future;
      expect(tokens.writes, ['first']);
      expect(bloc.state, isA<LoadingAccountState>());
      tokens.pendingRemoval!.complete();
      await authenticated;
      expect(tokens.writes, ['first', 'second']);
      expect(tokens.current, 'second');
    },
  );

  test(
    'failed logout retries removal instead of silently logging in again',
    () async {
      tokens.current = 'first';
      final bloc = createBloc();
      await bloc.stream.firstWhere((state) => state is AuthenticatedState);
      tokens.removeSucceeds = false;
      final failed = await _dispatch<ErrorAccountState>(
        bloc,
        UnauthenticateEvent(),
      );
      expect(failed.retryEvent, isA<UnauthenticateEvent>());
      tokens.removeSucceeds = true;
      await _dispatch<UnauthenticatedState>(bloc, failed.retryEvent);
      expect(tokens.current, isNull);
    },
  );

  testWidgets('saved-account load errors have a working retry', (tester) async {
    final factory = MockCompanionFactory();
    await factory.initializeServices();
    factory.tokenService = tokens;
    factory.accountService = accounts..failLoading = true;
    await tester.pumpWidget(GuildWars2Companion(companionFactory: factory));
    await tester.pumpAndSettle();
    expect(
      find.text('Something went wrong while loading saved accounts'),
      findsOneWidget,
    );
    accounts.failLoading = false;
    await tester.tap(find.text('Click here to try again'));
    await tester.pumpAndSettle();
    expect(find.text('first account'), findsOneWidget);
  });

  testWidgets('switching isolates routes, permissions and late account data', (
    tester,
  ) async {
    final factory = MockCompanionFactory();
    await factory.initializeServices();
    tokens.current = 'first';
    final wallet = _Wallet(tokens);
    factory.tokenService = tokens;
    factory.accountService = accounts;
    factory.walletService = wallet;
    factory.notificationService = _Notifications();
    factory.configurationService.themeMode = ThemeMode.dark;
    await tester.pumpWidget(GuildWars2Companion(companionFactory: factory));
    await tester.pumpAndSettle();
    var context = tester.element(find.byType(TabPage));
    final accountBloc = context.read<AccountBloc>();
    final oldWallet = context.read<WalletBloc>();
    final oldPvp = context.read<PvpBloc>();
    final configuration = context.read<ConfigurationBloc>();
    final notifications = context.read<NotificationBloc>();
    expect((oldWallet.state as LoadedWalletState).currencies.single.value, 11);

    context.read<TabBloc>().add(SelectTabEvent(1));
    await tester.pumpAndSettle();
    wallet.pending = Completer<List<WalletEntry>>();
    oldWallet.add(LoadWalletEvent());
    await tester.pump();
    expect(wallet.reloadStarted.isCompleted, isTrue);
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Previous account detail')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Previous account detail'), findsOneWidget);

    tokens.pendingRemoval = Completer<void>();
    accountBloc.add(UnauthenticateEvent());
    await tester.pump();
    await tester.pump();
    expect(tokens.removalStarted.isCompleted, isTrue);
    expect(find.text('Previous account detail'), findsNothing);
    expect(oldWallet.isClosed, isTrue);
    expect(oldPvp.isClosed, isTrue);
    expect(find.byType(TabPage), findsNothing);
    tokens.pendingRemoval!.complete();
    tokens.pendingRemoval = null;
    await tester.pumpAndSettle();
    await tester.tap(find.text('restricted account'));
    await tester.pumpAndSettle();
    context = tester.element(find.byType(TabPage));
    final restrictedWallet = context.read<WalletBloc>();
    expect(identical(oldWallet, restrictedWallet), isFalse);
    expect(find.byKey(const Key('Icon_Home_Active')), findsOneWidget);
    expect(find.text('Wallet'), findsNothing);
    expect((context.read<TabBloc>().state as TabInitializedState).index, 0);
    expect((accountBloc.state as AuthenticatedState).account.id, 'first');
    expect(find.byKey(const Key('Icon_Characters')), findsNothing);
    wallet.pending!.complete([WalletEntry(id: 42, value: 991)]);
    wallet.pending = null;
    await tester.pumpAndSettle();
    expect(restrictedWallet.state, isA<LoadingWalletState>());

    accountBloc.add(UnauthenticateEvent());
    await tester.pumpAndSettle();
    await tester.tap(find.text('second account'));
    await tester.pumpAndSettle();
    context = tester.element(find.byType(TabPage));
    expect(
      (context.read<WalletBloc>().state as LoadedWalletState)
          .currencies
          .single
          .value,
      22,
    );
    expect(identical(context.read<ConfigurationBloc>(), configuration), isTrue);
    expect(identical(context.read<NotificationBloc>(), notifications), isTrue);
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}

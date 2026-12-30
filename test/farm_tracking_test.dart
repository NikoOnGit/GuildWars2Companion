import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/models/token_entry.dart';
import 'package:guildwars2_companion/features/account/models/token_info.dart';
import 'package:guildwars2_companion/features/account/repositories/account.dart';
import 'package:guildwars2_companion/features/account/services/account.dart';
import 'package:guildwars2_companion/features/account/services/token.dart';
import 'package:guildwars2_companion/features/bank/models/material.dart'
    as bank;
import 'package:guildwars2_companion/features/bank/services/bank.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/farm_tracking/bloc/farm_tracking_cubit.dart';
import 'package:guildwars2_companion/features/farm_tracking/pages/farm_tracking.dart';
import 'package:guildwars2_companion/features/farm_tracking/repositories/farm_tracking.dart';
import 'package:guildwars2_companion/features/farm_tracking/services/farm_session.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/item_search/models/item_search.dart';
import 'package:guildwars2_companion/features/wallet/models/currency.dart';
import 'package:guildwars2_companion/features/wallet/models/wallet.dart';
import 'package:guildwars2_companion/features/wallet/services/wallet.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/account_fixture.dart';

const _permissions = ['account', 'characters', 'inventories'];

InventoryItem _stack(int id, int count) =>
    InventoryItem.fromJson({'id': id, 'count': count});

class _BankService extends Fake implements BankService {
  List<InventoryItem> bankItems = [];
  int materialCount = 0;
  bool failBank = false;
  bool failAll = false;

  @override
  Future<List<InventoryItem>> getBank() async {
    if (failBank || failAll) throw Exception('offline');
    return bankItems;
  }

  @override
  Future<List<InventoryItem>> getInventory() async {
    if (failAll) throw Exception('offline');
    return [InventoryItem.empty()];
  }

  @override
  Future<List<bank.Material>> getMaterials() async {
    if (failAll) throw Exception('offline');
    return [
      bank.Material.fromJson({'id': 10, 'category': 1, 'count': materialCount}),
    ];
  }
}

class _CharacterService extends Fake implements CharacterService {
  int carried = 0;
  Completer<void>? gate;

  @override
  Future<List<Character>> getCharacters() async {
    await gate?.future;
    return [
      Character.fromJson({
        'name': 'Example',
        'race': 'Asura',
        'gender': 'Female',
        'profession': 'Guardian',
        'level': 80,
        'age': 1,
        'created': '2020-01-01T00:00:00Z',
        'deaths': 0,
        'bags': [
          {
            'id': 1,
            'size': 4,
            'inventory': [
              if (carried > 0) {'id': 10, 'count': carried},
            ],
          },
        ],
      }),
    ];
  }
}

class _ItemService extends Fake implements ItemService {
  @override
  Future<List<Item>> getAvailableItems(
    List<int> itemIds, {
    required void Function(Object error, StackTrace stackTrace) onFailure,
  }) async => [];
}

class _WalletService extends Fake implements WalletService {
  Map<int, int> balances = {};
  bool fail = false;

  @override
  Future<List<WalletEntry>> getWallet() async {
    if (fail) throw Exception('offline');
    return [
      for (final MapEntry(key: id, value: value) in balances.entries)
        WalletEntry.fromJson({'id': id, 'value': value}),
    ];
  }

  @override
  Future<CurrencyCatalog> getCurrency() async => CurrencyCatalog(
    currencies: [
      Currency(id: 1, name: 'Coin', description: '', order: 1, icon: ''),
      Currency(id: 2, name: 'Karma', description: '', order: 2, icon: ''),
    ],
  );
}

class _SavedKeys extends Fake implements AccountService {
  final entries = [
    for (final (index, name) in [
      'account-1 name',
      'account-2 name',
      'account-2 name',
    ].indexed)
      TokenEntry(id: index + 1, name: name, date: '', token: 'key $index'),
  ];

  @override
  Future<List<TokenEntry>> getTokens() async => entries;

  @override
  Future<void> removeToken(int tokenId) async =>
      entries.removeWhere((entry) => entry.id == tokenId);
}

class _FailingSessions extends Fake implements FarmSessionService {
  @override
  Future<void> deleteForAccount(String accountName) async =>
      throw StateError('storage');
}

class _AccountBloc extends Fake implements AccountBloc {
  @override
  AccountState get state => AuthenticatedState(
    createTestAccount(),
    TokenInfo(permissions: [..._permissions, 'wallet']),
  );

  @override
  Stream<AccountState> get stream => const Stream.empty();
}

void main() {
  late _BankService bankService;
  late _CharacterService characterService;
  late _WalletService walletService;
  late FarmTrackingCubit cubit;

  Future<FarmTrackingCubit> open([String accountId = 'account-1']) async {
    final opened = FarmTrackingCubit(
      repository: FarmTrackingRepository(
        bankService: bankService,
        characterService: characterService,
        itemService: _ItemService(),
        walletService: walletService,
      ),
      sessions: FarmSessionService(),
      accountId: accountId,
      accountName: '$accountId name',
    );
    if (opened.state.busy) await opened.stream.firstWhere((s) => !s.busy);
    return opened;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    bankService = _BankService();
    characterService = _CharacterService();
    walletService = _WalletService();
    cubit = await open();
  });

  tearDown(() => cubit.close());

  Map<int, int> changes([FarmTrackingCubit? of]) => {
    for (final change in (of ?? cubit).state.comparison!.changes)
      change.id: change.amount,
  };

  Map<int, int> currencyChanges([FarmTrackingCubit? of]) => {
    for (final change in (of ?? cubit).state.comparison!.currencyChanges)
      change.id: change.amount,
  };

  test('tracks currencies apart from items with the same ID', () async {
    const permissions = [..._permissions, 'wallet'];
    walletService.balances = {1: 100, 2: 50, 10: 7};
    await cubit.takeSnapshot(permissions);

    walletService.balances = {1: 350, 2: 20, 10: 7, 23: 5};
    bankService.materialCount = 4;
    await cubit.takeSnapshot(permissions);
    expect(currencyChanges(), {1: 250, 23: 5, 2: -30});
    expect(changes(), {10: 4});
    expect(cubit.state.currencies[2]!.name, 'Karma');

    final restored = await open();
    expect(currencyChanges(restored), {1: 250, 23: 5, 2: -30});
    await restored.close();
  });

  test('never treats an unread wallet as empty', () async {
    const permissions = [..._permissions, 'wallet'];
    walletService.balances = {1: 100};
    await cubit.takeSnapshot(permissions);

    walletService.fail = true;
    await cubit.takeSnapshot(permissions);

    expect(currencyChanges(), isEmpty);
    expect(cubit.state.comparison!.walletCompared, isFalse);
  });

  test('restores a saved session for the same account only', () async {
    bankService.bankItems = [_stack(10, 5)];
    await cubit.takeSnapshot(_permissions);

    final restored = await open();
    expect(restored.state.start, isNotNull);
    expect(restored.state.comparison, isNull);
    bankService.bankItems = [_stack(10, 9)];
    await restored.takeSnapshot(_permissions);
    expect(changes(restored), {10: 4});

    final reopened = await open();
    expect(changes(reopened), {10: 4});
    final other = await open('account-2');
    expect(other.state.start, isNull);

    reopened.reset();
    final cleared = await open();
    expect(cleared.state.start, isNull);

    for (final opened in [restored, reopened, other, cleared]) {
      await opened.close();
    }
  });

  test('ignores saved data it cannot read', () async {
    SharedPreferences.setMockInitialValues({
      'farm_session_account-1': '{"version":1,"start":{}}',
    });

    final restored = await open();

    expect(restored.state.start, isNull);
    await restored.close();
  });

  test('reports net changes and ignores moves between locations', () async {
    bankService.bankItems = [_stack(10, 5), _stack(20, 2)];
    await cubit.takeSnapshot(_permissions);
    expect(cubit.state.comparison, isNull);

    // 5 ore moved from the bank to a character, 3 were gathered.
    bankService.bankItems = [_stack(30, 1)];
    characterService.carried = 5;
    bankService.materialCount = 3;
    await cubit.takeSnapshot(_permissions);

    expect(changes(), {10: 3, 30: 1, 20: -2});
    expect(cubit.state.comparison!.notCompared, isEmpty);
  });

  test('never treats an unread location as empty', () async {
    bankService.bankItems = [_stack(20, 2)];
    await cubit.takeSnapshot(_permissions);

    bankService.failBank = true;
    await cubit.takeSnapshot(_permissions);
    expect(changes(), isEmpty);
    expect(cubit.state.comparison!.notCompared, {SearchSource.bank});

    final previous = cubit.state.comparison;
    bankService.failAll = true;
    await cubit.takeSnapshot(['account', 'inventories']);
    expect(cubit.state.failed, isTrue);
    expect(cubit.state.comparison, same(previous));
  });

  test('ignores repeated requests and finishes safely after closing', () async {
    characterService.gate = Completer<void>();
    final first = cubit.takeSnapshot(_permissions);
    await cubit.takeSnapshot(_permissions);
    cubit.reset();
    expect(cubit.state.busy, isTrue);

    await cubit.close();
    characterService.gate!.complete();
    await first;
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
  });

  Future<Set<String>> savedSessions() async =>
      (await SharedPreferences.getInstance()).getKeys();

  AccountRepository repository(
    _SavedKeys keys, [
    FarmSessionService sessions = const FarmSessionService(),
  ]) => AccountRepository(
    accountService: keys,
    tokenService: TokenService(),
    farmSessions: sessions,
  );

  Future<void> startSessions() async {
    await cubit.takeSnapshot(_permissions);
    final other = await open('account-2');
    await other.takeSnapshot(_permissions);
    await other.close();
  }

  test('removing a key deletes only the data of its account', () async {
    await startSessions();
    final keys = _SavedKeys();

    await repository(keys).removeToken(1);

    expect(await savedSessions(), {'farm_session_account-2'});
    expect(keys.entries.map((entry) => entry.id), [2, 3]);
  });

  test('keeps account data until its last key is removed', () async {
    await startSessions();
    final keys = _SavedKeys();

    await repository(keys).removeToken(2);
    expect(await savedSessions(), contains('farm_session_account-2'));

    await repository(keys).removeToken(3);
    expect(await savedSessions(), {'farm_session_account-1'});
  });

  test('keeps the key when its data cannot be deleted', () async {
    final keys = _SavedKeys();

    await expectLater(
      repository(keys, _FailingSessions()).removeToken(1),
      throwsStateError,
    );

    expect(keys.entries, hasLength(3));
  });

  testWidgets('runs a session in French on a narrow screen', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AccountBloc>.value(value: _AccountBloc()),
          BlocProvider<FarmTrackingCubit>.value(value: cubit),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: const FarmTrackingPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> press(String label) async {
      await tester.scrollUntilVisible(
        find.text(label),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await press('Démarrer la session');
    bankService.materialCount = 4;
    walletService.balances = {1: 12345678, 2: 4000000};
    await press('Comparer maintenant');
    for (final text in ['Coin', 'Karma', '+4']) {
      await tester.scrollUntilVisible(
        find.text(text),
        100,
        scrollable: find.byType(Scrollable).first,
      );
    }
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Nouvelle session'),
      -100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.text('Nouvelle session'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nouvelle session').last);
    await tester.pumpAndSettle();
    expect(cubit.state.start, isNull);
  });
}

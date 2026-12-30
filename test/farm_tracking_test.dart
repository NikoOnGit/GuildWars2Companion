import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/models/token_info.dart';
import 'package:guildwars2_companion/features/bank/models/material.dart'
    as bank;
import 'package:guildwars2_companion/features/bank/services/bank.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/farm_tracking/bloc/farm_tracking_cubit.dart';
import 'package:guildwars2_companion/features/farm_tracking/pages/farm_tracking.dart';
import 'package:guildwars2_companion/features/farm_tracking/repositories/farm_tracking.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/item_search/models/item_search.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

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

class _AccountBloc extends Fake implements AccountBloc {
  @override
  AccountState get state => AuthenticatedState(
    createTestAccount(),
    TokenInfo(permissions: _permissions),
  );

  @override
  Stream<AccountState> get stream => const Stream.empty();
}

void main() {
  late _BankService bankService;
  late _CharacterService characterService;
  late FarmTrackingCubit cubit;

  setUp(() {
    bankService = _BankService();
    characterService = _CharacterService();
    cubit = FarmTrackingCubit(
      repository: FarmTrackingRepository(
        bankService: bankService,
        characterService: characterService,
        itemService: _ItemService(),
      ),
    );
  });

  tearDown(() => cubit.close());

  Map<int, int> changes() => {
    for (final change in cubit.state.comparison!.changes)
      change.id: change.amount,
  };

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
    await press('Comparer maintenant');
    await tester.scrollUntilVisible(
      find.text('+4'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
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

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/account/models/token_info.dart';
import 'package:guildwars2_companion/features/bank/bloc/bank_bloc.dart';
import 'package:guildwars2_companion/features/character/bloc/character_bloc.dart';
import 'package:guildwars2_companion/features/character/models/character.dart';
import 'package:guildwars2_companion/features/item/models/inventory.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item_search/models/item_search.dart';
import 'package:guildwars2_companion/features/item_search/pages/item_search.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'support/account_fixture.dart';

const _permissions = ['account', 'characters', 'inventories'];

Item _item(int id, String name) => Item.fromJson({
  'id': id,
  'name': name,
  'type': 'Consumable',
  'level': 0,
  'rarity': 'Basic',
  'vendor_value': 1,
});

InventoryItem _stack(int id, int count, {String? name}) {
  final entry = InventoryItem.fromJson({'id': id, 'count': count});
  if (name != null) entry.itemInfo = _item(id, name);
  return entry;
}

Character _character() {
  final character = Character.fromJson({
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
          {'id': 10, 'count': 2},
          null,
          {'id': 10, 'count': 3},
        ],
      },
    ],
    // Two identical rings, repeated by the equipment tab that uses them.
    'equipment': [
      {'id': 20, 'slot': 'Ring1'},
      {'id': 20, 'slot': 'Ring2'},
    ],
    'equipment_tabs': [
      {
        'tab': 1,
        'is_active': true,
        'name': '',
        'equipment': [
          {'id': 20, 'slot': 'Ring1'},
          {'id': 20, 'slot': 'Ring2'},
        ],
      },
    ],
  });
  character.bags.single.itemInfo = _item(1, 'Small Bag');
  for (final entry in character.bags.single.inventory) {
    if (entry.id != -1) entry.itemInfo = _item(10, 'Mithril Ore');
  }
  for (final entry in [
    ...character.equipment,
    ...character.equipmentTabs.single.equipment,
  ]) {
    entry.itemInfo = _item(20, 'Mithril Ring');
  }
  return character;
}

LoadedCharactersState _characters() =>
    LoadedCharactersState([_character()], itemsLoaded: true);

class _AccountBloc extends Fake implements AccountBloc {
  @override
  AccountState get state => AuthenticatedState(
    createTestAccount(),
    TokenInfo(permissions: _permissions),
  );

  @override
  Stream<AccountState> get stream => const Stream.empty();
}

class _BankBloc extends Fake implements BankBloc {
  @override
  final BankState state;
  final events = <BankEvent>[];

  _BankBloc(this.state);

  @override
  Stream<BankState> get stream => const Stream.empty();

  @override
  void add(BankEvent event) => events.add(event);
}

class _CharacterBloc extends Fake implements CharacterBloc {
  @override
  final CharacterState state;
  final events = <CharacterEvent>[];

  _CharacterBloc(this.state);

  @override
  Stream<CharacterState> get stream => const Stream.empty();

  @override
  void add(CharacterEvent event) => events.add(event);
}

void main() {
  final bank = LoadedBankState(
    bankRequested: true,
    bank: [
      InventoryItem.empty(),
      _stack(10, 250, name: 'Mithril Ore'),
      _stack(10, 7, name: 'Mithril Ore'),
      _stack(30, 1),
    ],
    inventory: [],
    materialCategories: [],
  );

  test('groups quantities by location without double counting', () {
    final index = ItemSearchIndex.from(
      bankState: bank,
      characterState: _characters(),
      permissions: _permissions,
    );

    final results = index.search('  MITHRIL ');
    expect(
      [
        for (final location in results)
          for (final entry in location.items)
            (location.type, location.character, entry.id, entry.quantity),
      ],
      [
        (SearchLocationType.bank, null, 10, 257),
        (SearchLocationType.characterInventory, 'Example', 10, 5),
        (SearchLocationType.characterEquipment, 'Example', 20, 2),
      ],
    );
    // Items without details are found by ID only and mark the search.
    expect(index.search('30').single.items.single.id, 30);
    expect(index.search('1').single.items.single.item?.name, 'Small Bag');
    expect(index.search(''), isEmpty);
    expect(index.missingDetails, isTrue);
    expect(index.incomplete, isTrue);
  });

  test('reports sources that were not searched', () {
    final partial = ItemSearchIndex.from(
      bankState: LoadedBankState(bankRequested: true, bank: []),
      characterState: LoadedCharactersState([_character()]),
      permissions: _permissions,
    );
    expect(partial.sources, {
      SearchSource.bank: SearchSourceStatus.available,
      SearchSource.sharedInventory: SearchSourceStatus.unavailable,
      SearchSource.materials: SearchSourceStatus.unavailable,
      SearchSource.characters: SearchSourceStatus.loading,
    });
    expect(partial.locations, isEmpty);

    final restricted = ItemSearchIndex.from(
      bankState: bank,
      characterState: _characters(),
      permissions: ['account', 'inventories'],
    );
    expect(
      restricted.sources[SearchSource.characters],
      SearchSourceStatus.noPermission,
    );
    expect(restricted.search('ring'), isEmpty);

    final failed = ItemSearchIndex.from(
      bankState: ErrorBankState(),
      characterState: ErrorCharactersState(),
      permissions: _permissions,
    );
    expect(failed.sources.values.toSet(), {SearchSourceStatus.unavailable});
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    required _BankBloc bankBloc,
    required _CharacterBloc characterBloc,
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AccountBloc>.value(value: _AccountBloc()),
          BlocProvider<BankBloc>.value(value: bankBloc),
          BlocProvider<CharacterBloc>.value(value: characterBloc),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const ItemSearchPage(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('loads character items and shows results as the user types', (
    tester,
  ) async {
    final characterBloc = _CharacterBloc(LoadedCharactersState([_character()]));
    await pumpPage(
      tester,
      bankBloc: _BankBloc(bank),
      characterBloc: characterBloc,
    );
    expect(characterBloc.events.single, isA<LoadCharacterDetailsEvent>());
    expect(find.text('Still loading: Characters'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'mithril');
    await tester.pump();
    expect(find.text('Quantity: 257'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'unobtainium');
    await tester.pump();
    expect(
      find.text(
        'No matches in the items searched so far. The search is incomplete.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('retry and notices fit narrow enlarged French text', (
    tester,
  ) async {
    final bankBloc = _BankBloc(ErrorBankState());
    final characterBloc = _CharacterBloc(_characters());
    await pumpPage(
      tester,
      bankBloc: bankBloc,
      characterBloc: characterBloc,
      locale: const Locale('fr'),
      textScale: 1.5,
    );
    expect(characterBloc.events, isEmpty);

    await tester.enterText(find.byType(TextField), 'mithril');
    await tester.pump();
    await tester.ensureVisible(find.text('Réessayer'));
    await tester.pump();
    await tester.tap(find.text('Réessayer'));
    expect(bankBloc.events.single, isA<LoadBankEvent>());
    expect(characterBloc.events.single, isA<RefreshCharacterDetailsEvent>());
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

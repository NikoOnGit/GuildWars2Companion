import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/features/bank/bloc/bank_bloc.dart';
import 'package:guildwars2_companion/features/bank/models/bank_data.dart';
import 'package:guildwars2_companion/features/bank/pages/bank.dart';
import 'package:guildwars2_companion/features/bank/pages/build_selection.dart';
import 'package:guildwars2_companion/features/bank/pages/generic_bank.dart';
import 'package:guildwars2_companion/features/bank/pages/material.dart';
import 'package:guildwars2_companion/features/bank/repositories/bank.dart';
import 'package:guildwars2_companion/features/bank/services/bank.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/repositories/build.dart';
import 'package:guildwars2_companion/features/build/services/build.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/item/widgets/item_box.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

import 'support/api_fixture.dart';

class _Items extends Fake implements ItemService {
  bool missing = false;
  bool fail = false;
  bool missingSkin = false;
  Set<int> missingIds = {};

  @override
  Future<List<Item>> getItems(List<int> ids) async => missing
      ? []
      : [
          for (final id in ids.where((id) => !missingIds.contains(id)))
            Item.fromJson({
              'id': id,
              'name': 'Fixture item',
              'type': 'Consumable',
              'level': 0,
              'rarity': 'Basic',
              'vendor_value': 1,
            }),
        ];

  @override
  Future<List<Skin>> getSkins(List<int> ids) async => [
    for (final id in ids)
      if (!missingSkin)
        Skin(id: id, name: 'Skin', type: 'Armor', rarity: 'Basic'),
  ];

  @override
  Future<List<Item>> getAvailableItems(
    List<int> ids, {
    required void Function(Object, StackTrace) onFailure,
  }) {
    if (fail) throw StateError('Item cache unavailable');
    return getItems(ids);
  }

  @override
  Future<List<Skin>> getAvailableSkins(
    List<int> ids, {
    required void Function(Object, StackTrace) onFailure,
  }) => getSkins(ids);
}

class _Builds extends Fake implements BuildRepository {
  int calls = 0;
  Completer<List<Build>>? pending;
  List<Build> builds = [];

  @override
  Future<List<Build>> getBuildStorage() async {
    calls++;
    return pending?.future ?? builds;
  }
}

class _Bank extends Fake implements BankRepository {
  int calls = 0;
  Completer<BankData>? pending;

  @override
  Future<BankData> getBankData() async {
    calls++;
    return (calls == 1 ? pending?.future : null) ??
        Future.value(BankData(bank: [], inventory: [], materialCategories: []));
  }
}

ApiFixture _api() => ApiFixture({
  Urls.inventoryUrl: [],
  Urls.bankUrl: [
    null,
    {'id': 42, 'count': 2},
  ],
  Urls.materialUrl: [
    {'id': 42, 'category': 1, 'count': 7},
  ],
  Urls.materialCategoryUrl: [
    {
      'id': 1,
      'name': 'Fixture materials',
      'items': [42],
      'order': 0,
    },
  ],
});

Widget _localizedApp(Widget home, {Locale locale = const Locale('en')}) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: [
        ...GlobalMaterialLocalizations.delegates,
        ...AppLocalizations.localizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

// Keeps every bank menu button built in the lazy list.
void _useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('French bank errors retry without losing available data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = _api();
    addTearDown(api.dio.close);
    api.statusCodes[Urls.bankUrl] = 503;
    final bloc = BankBloc(
      bankRepository: BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: _Items(),
      ),
      buildRepository: _Builds(),
    );
    addTearDown(bloc.close);
    bloc.add(LoadBankEvent(loadBank: true, loadBuilds: false));
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: _localizedApp(
          GenericBankPage(BankType.BANK),
          locale: const Locale('fr'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Une erreur s’est produite lors du chargement de la banque'),
      findsOneWidget,
    );
    api.statusCodes.clear();
    await tester.ensureVisible(find.text('Appuyez ici pour réessayer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appuyez ici pour réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2 emplacements'), findsOneWidget);
    expect(tester.widget<ItemBox>(find.byType(ItemBox).last).quantity, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('French build storage shows unavailable details', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final builds = _Builds()
      ..builds = [
        Build(name: '', profession: 'Guardian')..metadataIncomplete = true,
      ];
    final bloc = BankBloc(bankRepository: _Bank(), buildRepository: builds);
    addTearDown(bloc.close);
    bloc.add(LoadBankEvent(loadBank: false, loadBuilds: true));
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: _localizedApp(
          BankBuildSelectionPage(),
          locale: const Locale('fr'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Configuration sans nom'), findsOneWidget);
    expect(
      find.text('Certains détails de configuration sont indisponibles.'),
      findsOneWidget,
    );
    expect(find.text('Réessayer les détails de configuration'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('build storage retains names and retries missing details', (
    tester,
  ) async {
    final build = Build(name: 'Saved build', profession: 'Guardian')
      ..metadataIncomplete = true;
    final builds = _Builds()..builds = [build];
    final bloc = BankBloc(bankRepository: _Bank(), buildRepository: builds);
    addTearDown(bloc.close);
    bloc.add(LoadBankEvent(loadBank: false, loadBuilds: true));
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: _localizedApp(BankBuildSelectionPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Saved build'), findsOneWidget);
    expect(find.text('Details unavailable'), findsOneWidget);
    final button = tester.widget<CompanionButton>(
      find.widgetWithText(CompanionButton, 'Saved build'),
    );
    expect(button.onTap, isNull);
    build.metadataIncomplete = false;
    await tester.tap(find.text('Retry build details'));
    await tester.pumpAndSettle();
    expect(builds.calls, 2);
    expect(find.text('Details unavailable'), findsNothing);
    final recovered = tester.widget<CompanionButton>(
      find.widgetWithText(CompanionButton, 'Saved build'),
    );
    expect(recovered.onTap, isNotNull);
  });

  for (final endpoint in [
    Urls.bankUrl,
    Urls.inventoryUrl,
    Urls.materialUrl,
    Urls.materialCategoryUrl,
  ]) {
    test('failure of $endpoint preserves the other bank sections', () async {
      final api = _api();
      addTearDown(api.dio.close);
      api.responses[Urls.inventoryUrl] = [
        {'id': 42, 'count': 3},
      ];
      api.statusCodes[endpoint] = 503;
      final repository = BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: _Items(),
      );
      final data = await repository.getBankData();
      expect(data.bank == null, endpoint == Urls.bankUrl);
      expect(data.inventory == null, endpoint == Urls.inventoryUrl);
      expect(data.materialCategories == null, endpoint == Urls.materialUrl);
      if (data.bank != null) expect(data.bank!.last.count, 2);
      if (data.inventory != null) expect(data.inventory!.single.count, 3);
      if (data.materialCategories != null) {
        expect(data.materialCategories!.single.materials.single.count, 7);
      }
      api.statusCodes.clear();
      final recovered = await repository.getBankData();
      expect(recovered.bank!.last.count, 2);
      expect(recovered.inventory!.single.count, 3);
      expect(recovered.materialCategories!.single.materials.single.count, 7);
    });
  }

  test(
    'malformed materials are unavailable rather than an empty success',
    () async {
      final api = _api();
      addTearDown(api.dio.close);
      api.responses[Urls.materialUrl] = [null];
      final data = await BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: _Items(),
      ).getBankData();
      expect(data.materialCategories, isNull);
      expect(data.bank!.last.count, 2);
    },
  );

  test('malformed nested inventory data does not block the bank', () async {
    final api = _api();
    addTearDown(api.dio.close);
    api.responses[Urls.inventoryUrl] = [
      {
        'id': 42,
        'count': 1,
        'upgrades': ['invalid'],
      },
    ];
    final data = await BankRepository(
      bankService: BankService(dio: api.dio),
      itemService: _Items(),
    ).getBankData();
    expect(data.inventory, isNull);
    expect(data.bank!.last.count, 2);
    expect(data.materialCategories!.single.materials.single.count, 7);
  });

  test('cancelled bank requests propagate', () async {
    final api = _api();
    addTearDown(api.dio.close);
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.path == Urls.bankUrl) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.cancel,
              ),
            );
          } else {
            handler.next(options);
          }
        },
      ),
    );
    await expectLater(
      BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: _Items(),
      ).getBankData(),
      throwsA(isA<DioException>()),
    );
  });

  test(
    'partial material categories retain valid records and group unknown IDs',
    () async {
      final api = _api();
      addTearDown(api.dio.close);
      api.responses[Urls.materialUrl] = [
        {'id': 42, 'category': 1, 'count': 7},
        {'id': 43, 'category': 2, 'count': 9},
      ];
      api.responses[Urls.materialCategoryUrl] = [
        {
          'id': 1,
          'name': 'Known',
          'items': [42],
          'order': 0,
        },
        {
          'id': 2,
          'name': 'Ambiguous',
          'items': [43],
          'order': 1,
        },
        {
          'id': 2,
          'name': 'Duplicate',
          'items': [43],
          'order': 1,
        },
        {
          'id': 3,
          'name': 'Invalid',
          'items': ['bad'],
          'order': 2,
        },
      ];
      api.statusCodes[Urls.materialCategoryUrl] = 206;
      final data = await BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: _Items(),
      ).getBankData();
      expect(data.metadataIncomplete, isTrue);
      expect(data.materialCategories!.map((c) => c.name), [
        'Known',
        'Category 2 (details unavailable)',
      ]);
      expect(data.materialCategories!.last.materials.single.count, 9);
    },
  );

  test(
    'missing skin and upgrade metadata do not erase account items',
    () async {
      final api = _api();
      addTearDown(api.dio.close);
      api.responses[Urls.bankUrl] = [
        {
          'id': 42,
          'count': 3,
          'skin': 90,
          'upgrades': [7],
        },
      ];
      final items = _Items()
        ..missingSkin = true
        ..missingIds = {7};
      final repository = BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: items,
      );
      final incomplete = await repository.getBankData();
      expect(incomplete.metadataIncomplete, isTrue);
      expect(incomplete.bank!.single.count, 3);
      expect(incomplete.bank!.single.itemInfo!.id, 42);
      expect(incomplete.bank!.single.metadataIncomplete, isTrue);
      items.missingSkin = false;
      items.missingIds.clear();
      final recovered = await repository.getBankData();
      expect(recovered.metadataIncomplete, isFalse);
      expect(recovered.bank!.single.metadataIncomplete, isFalse);
      expect(recovered.bank!.single.skinInfo!.id, 90);
      expect(recovered.bank!.single.upgradesInfo.single.id, 7);
    },
  );

  test(
    'material quantities survive missing item metadata and recover',
    () async {
      final api = _api();
      addTearDown(api.dio.close);
      final items = _Items();
      final repository = BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: items,
      );
      api.responses[Urls.bankUrl] = [];
      items.missing = true;
      final incomplete = await repository.getBankData();
      expect(incomplete.metadataIncomplete, isTrue);
      expect(incomplete.materialCategories!.single.materials.single.count, 7);
      expect(
        incomplete.materialCategories!.single.materials.single.itemInfo,
        isNull,
      );
      items.missing = false;
      final recovered = await repository.getBankData();
      expect(
        recovered.materialCategories!.single.materials.single.itemInfo!.id,
        42,
      );
    },
  );

  test(
    'bank retries are ordered and keep the permission-selected scope',
    () async {
      final bank = _Bank()..pending = Completer<BankData>();
      final builds = _Builds();
      final bloc = BankBloc(bankRepository: bank, buildRepository: builds);
      addTearDown(bloc.close);
      final loaded = bloc.stream.firstWhere((s) => s is LoadedBankState);
      bloc.add(LoadBankEvent(loadBank: true, loadBuilds: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(LoadBankEvent());
      await Future<void>.delayed(Duration.zero);
      final startedBeforeRelease = bank.calls;
      final pending = bank.pending!;
      bank.pending = null;
      pending.completeError(StateError('First request failed'));
      await loaded;
      await Future<void>.delayed(Duration.zero);
      expect(startedBeforeRelease, 1);
      expect(bank.calls, 2);
      expect(builds.calls, 0);
      expect(bloc.state, isA<LoadedBankState>());
    },
  );

  for (final loadBank in [true, false]) {
    testWidgets(
      'bank actions reflect loaded permission scope (inventory: $loadBank)',
      (tester) async {
        final bloc = BankBloc(
          bankRepository: _Bank(),
          buildRepository: _Builds(),
        );
        addTearDown(bloc.close);
        final loaded = bloc.stream.firstWhere((s) => s is LoadedBankState);
        bloc.add(LoadBankEvent(loadBank: loadBank, loadBuilds: !loadBank));
        await loaded;
        await tester.pumpWidget(
          BlocProvider.value(value: bloc, child: _localizedApp(BankPage())),
        );
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(CompanionButton, 'Bank'),
          loadBank ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Materials'),
          loadBank ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Shared inventory'),
          loadBank ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Build storage'),
          loadBank ? findsNothing : findsOneWidget,
        );
      },
    );
  }

  for (final (status, page, endpoint) in [
    (403, MaterialBankPage(), Urls.materialUrl),
    (503, GenericBankPage(BankType.BANK), Urls.bankUrl),
  ]) {
    testWidgets(
      'bank/storage shows HTTP $status failure and recovers on retry',
      (tester) async {
        final api = _api();
        addTearDown(api.dio.close);
        api.statusCodes[endpoint] = status;
        final builds = _Builds();
        final bloc = BankBloc(
          bankRepository: BankRepository(
            bankService: BankService(dio: api.dio),
            itemService: _Items(),
          ),
          buildRepository: builds,
        );
        addTearDown(bloc.close);
        bloc.add(LoadBankEvent(loadBank: true, loadBuilds: false));
        await tester.pumpWidget(
          BlocProvider.value(value: bloc, child: _localizedApp(page)),
        );
        await tester.pumpAndSettle();
        expect(find.text('Click here to try again'), findsOneWidget);
        api.statusCodes.clear();
        await tester.tap(find.text('Click here to try again'));
        await tester.pumpAndSettle();
        expect(bloc.state, isA<LoadedBankState>());
        expect(find.text('Click here to try again'), findsNothing);
        expect(builds.calls, 0);
        if (status == 403) {
          expect(find.text('Fixture materials'), findsOneWidget);
          expect(tester.widget<ItemBox>(find.byType(ItemBox)).quantity, 7);
        } else {
          expect(find.text('1 / 2 slots'), findsOneWidget);
        }
      },
    );
  }

  testWidgets('bank navigation remains usable when materials fail', (
    tester,
  ) async {
    final api = _api();
    addTearDown(api.dio.close);
    api.statusCodes[Urls.materialUrl] = 503;
    final bloc = BankBloc(
      bankRepository: BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: _Items(),
      ),
      buildRepository: _Builds(),
    );
    addTearDown(bloc.close);
    bloc.add(LoadBankEvent(loadBank: true, loadBuilds: false));
    await tester.pumpWidget(
      BlocProvider.value(value: bloc, child: _localizedApp(BankPage())),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CompanionButton, 'Bank'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2 slots'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CompanionButton, 'Materials'));
    await tester.pumpAndSettle();
    expect(find.text('Click here to try again'), findsOneWidget);
    api.statusCodes.clear();
    await tester.tap(find.text('Click here to try again'));
    await tester.pumpAndSettle();
    expect(find.text('Fixture materials'), findsOneWidget);
    expect(tester.widget<ItemBox>(find.byType(ItemBox)).quantity, 7);
  });

  testWidgets('unknown material and category retain quantity and recover', (
    tester,
  ) async {
    final api = _api();
    addTearDown(api.dio.close);
    api.statusCodes[Urls.materialCategoryUrl] = 503;
    final items = _Items()..missing = true;
    final bloc = BankBloc(
      bankRepository: BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: items,
      ),
      buildRepository: _Builds(),
    );
    addTearDown(bloc.close);
    bloc.add(LoadBankEvent(loadBank: true, loadBuilds: false));
    await tester.pumpWidget(
      BlocProvider.value(value: bloc, child: _localizedApp(MaterialBankPage())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Category 1 (details unavailable)'), findsOneWidget);
    expect(find.text('ID 42'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Retry loading bank'), findsOneWidget);
    api.statusCodes.clear();
    items.missing = false;
    await tester.tap(find.text('Retry loading bank'));
    await tester.pumpAndSettle();
    expect(find.text('Fixture materials'), findsOneWidget);
    expect(find.text('Retry loading bank'), findsNothing);
    expect(tester.widget<ItemBox>(find.byType(ItemBox)).quantity, 7);
  });

  testWidgets(
    'bank slots show unknown item IDs and disable incomplete details',
    (tester) async {
      final api = _api();
      addTearDown(api.dio.close);
      api.responses[Urls.bankUrl] = [
        {'id': 42, 'count': 2, 'skin': 90},
        {'id': 43, 'count': 4, 'charges': 12},
      ];
      final items = _Items()
        ..missingSkin = true
        ..missingIds = {43};
      final bloc = BankBloc(
        bankRepository: BankRepository(
          bankService: BankService(dio: api.dio),
          itemService: items,
        ),
        buildRepository: _Builds(),
      );
      addTearDown(bloc.close);
      bloc.add(LoadBankEvent(loadBank: true, loadBuilds: false));
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: _localizedApp(GenericBankPage(BankType.BANK)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('2 / 2 slots'), findsOneWidget);
      expect(find.text('ID 43'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('Charges: 12'), findsOneWidget);
      expect(tester.widget<ItemBox>(find.byType(ItemBox)).enablePopup, isFalse);
      items.missingSkin = false;
      items.missingIds.clear();
      await tester.tap(find.text('Retry loading bank'));
      await tester.pumpAndSettle();
      expect(find.text('ID 43'), findsNothing);
      expect(
        tester
            .widgetList<ItemBox>(find.byType(ItemBox))
            .every((item) => item.enablePopup),
        isTrue,
      );
    },
  );

  testWidgets('empty materials still report unavailable categories', (
    tester,
  ) async {
    final api = _api();
    addTearDown(api.dio.close);
    api.responses[Urls.materialUrl] = [];
    api.statusCodes[Urls.materialCategoryUrl] = 503;
    final bloc = BankBloc(
      bankRepository: BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: _Items(),
      ),
      buildRepository: _Builds(),
    );
    addTearDown(bloc.close);
    bloc.add(LoadBankEvent(loadBank: true, loadBuilds: false));
    await tester.pumpWidget(
      BlocProvider.value(value: bloc, child: _localizedApp(MaterialBankPage())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Retry loading bank'), findsOneWidget);
    expect((bloc.state as LoadedBankState).materialCategories, isEmpty);
  });

  testWidgets('build storage failure leaves bank available and can retry', (
    tester,
  ) async {
    _useTallSurface(tester);
    final api = _api();
    addTearDown(api.dio.close);
    api.responses[Urls.buildStorageUrl] = [];
    api.statusCodes[Urls.buildStorageUrl] = 503;
    final bloc = BankBloc(
      bankRepository: BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: _Items(),
      ),
      buildRepository: BuildRepository(
        buildService: BuildService(dio: api.dio),
      ),
    );
    addTearDown(bloc.close);
    bloc.add(LoadBankEvent(loadBank: true, loadBuilds: true));
    await tester.pumpWidget(
      BlocProvider.value(value: bloc, child: _localizedApp(BankPage())),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CompanionButton, 'Bank'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2 slots'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Build storage'));
    await tester.pumpAndSettle();
    expect(find.text('Click here to try again'), findsOneWidget);
    api.statusCodes.clear();
    await tester.tap(find.text('Click here to try again'));
    await tester.pumpAndSettle();
    expect(find.text('Click here to try again'), findsNothing);
    expect((bloc.state as LoadedBankState).builds, isEmpty);
  });

  testWidgets('bank metadata failure leaves build storage available', (
    tester,
  ) async {
    _useTallSurface(tester);
    final api = _api();
    addTearDown(api.dio.close);
    final bloc = BankBloc(
      bankRepository: BankRepository(
        bankService: BankService(dio: api.dio),
        itemService: _Items()..fail = true,
      ),
      buildRepository: _Builds(),
    );
    addTearDown(bloc.close);
    bloc.add(LoadBankEvent(loadBank: true, loadBuilds: true));
    await tester.pumpWidget(
      BlocProvider.value(value: bloc, child: _localizedApp(BankPage())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Build storage'), findsOneWidget);
    await tester.tap(find.text('Build storage'));
    await tester.pumpAndSettle();
    expect(find.text('Click here to try again'), findsNothing);
    expect((bloc.state as LoadedBankState).builds, isEmpty);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CompanionButton, 'Bank'));
    await tester.pumpAndSettle();
    expect(find.text('Click here to try again'), findsOneWidget);
  });

  test('bank and build storage start in parallel', () async {
    final bank = _Bank()..pending = Completer<BankData>();
    final builds = _Builds()..pending = Completer<List<Build>>();
    final bloc = BankBloc(bankRepository: bank, buildRepository: builds);
    addTearDown(bloc.close);
    final loaded = bloc.stream.firstWhere((s) => s is LoadedBankState);
    bloc.add(LoadBankEvent(loadBank: true, loadBuilds: true));
    await Future<void>.delayed(Duration.zero);
    expect(bank.calls, 1);
    expect(builds.calls, 1);
    bank.pending!.complete(
      BankData(bank: [], inventory: [], materialCategories: []),
    );
    builds.pending!.complete([]);
    await loaded;
  });
}

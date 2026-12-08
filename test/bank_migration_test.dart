import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/features/bank/bloc/bank_bloc.dart';
import 'package:guildwars2_companion/features/bank/models/bank_data.dart';
import 'package:guildwars2_companion/features/bank/pages/bank.dart';
import 'package:guildwars2_companion/features/bank/pages/generic_bank.dart';
import 'package:guildwars2_companion/features/bank/pages/material.dart';
import 'package:guildwars2_companion/features/bank/repositories/bank.dart';
import 'package:guildwars2_companion/features/bank/services/bank.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/repositories/build.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/item/widgets/item_box.dart';

import 'support/api_fixture.dart';

class _Items extends Fake implements ItemService {
  bool missing = false;

  @override
  Future<List<Item>> getItems(List<int> ids) async => missing
      ? []
      : [
          for (final id in ids)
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
  Future<List<Skin>> getSkins(List<int> ids) async => [];
}

class _Builds extends Fake implements BuildRepository {
  int calls = 0;

  @override
  Future<List<Build>> getBuildStorage() async {
    calls++;
    return [];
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

void main() {
  test(
    'material hydration fails explicitly when item metadata is absent',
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
      await expectLater(repository.getBankData(), throwsStateError);
      items.missing = false;
      final recovered = await repository.getBankData();
      expect(
        recovered.materialCategories.single.materials.single.itemInfo!.id,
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
          BlocProvider.value(
            value: bloc,
            child: MaterialApp(home: BankPage()),
          ),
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
          BlocProvider.value(
            value: bloc,
            child: MaterialApp(home: page),
          ),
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
}

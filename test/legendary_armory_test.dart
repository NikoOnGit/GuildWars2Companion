import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/legendary_armory/bloc/legendary_armory_cubit.dart';
import 'package:guildwars2_companion/features/legendary_armory/models/armor_source.dart';
import 'package:guildwars2_companion/features/legendary_armory/models/legendary_armory.dart';
import 'package:guildwars2_companion/features/legendary_armory/pages/legendary_armory.dart';
import 'package:guildwars2_companion/features/legendary_armory/repositories/legendary_armory.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'support/api_fixture.dart';

Item _item(int id, String name, String type, [Map<String, dynamic>? details]) =>
    Item.fromJson({
      'id': id,
      'name': name,
      'type': type,
      'level': 80,
      'rarity': 'Legendary',
      'vendor_value': 0,
      'details': details,
    });

final _items = [
  _item(1, 'Gloves', 'Armor', {'type': 'Gloves', 'weight_class': 'Light'}),
  _item(2, 'Hood', 'Armor', {'type': 'Helm', 'weight_class': 'Light'}),
  _item(3, 'Ring', 'Trinket', {'type': 'Ring'}),
  _item(4, 'Relic', 'Relic'),
];

class _Items extends Fake implements ItemService {
  @override
  Future<List<Item>> getAvailableItems(
    List<int> itemIds, {
    required void Function(Object error, StackTrace stackTrace) onFailure,
  }) async => _items.where((item) => itemIds.contains(item.id)).toList();
}

ApiFixture _api() => ApiFixture({
  '/legendaryarmory?ids=all': [
    {'id': 1, 'max_count': 1},
    {'id': 2, 'max_count': 1},
    {'id': 3, 'max_count': 2},
    {'id': 4, 'max_count': 1},
    {'id': 5, 'max_count': 1},
  ],
  '/account/legendaryarmory': [
    {'id': 2, 'count': 1},
    {'id': 3, 'count': 1},
  ],
});

void main() {
  test('groups the armory and marks what the account has unlocked', () async {
    final armory = await LegendaryArmoryRepository(
      dio: _api().dio,
      itemService: _Items(),
    ).getArmory();

    expect(
      {
        for (final MapEntry(:key, :value) in armory.groups.entries)
          key: [for (final entry in value) (entry.id, entry.count)],
      },
      {
        // Head before hands, regardless of item ID.
        LegendaryGroup.lightArmor: [(2, 1), (1, 0)],
        LegendaryGroup.trinkets: [(3, 1)],
        LegendaryGroup.upgrades: [(4, 0)],
        LegendaryGroup.other: [(5, 0)],
      },
    );
    expect(armory.missingDetails, isTrue);
  });

  test('orders armor by where it is earned, then tier, then slot', () {
    LegendaryEntry armor(int id, String slot) => LegendaryEntry(
      id: id,
      maxCount: 1,
      count: 0,
      item: _item(id, slot, 'Armor', {'type': slot, 'weight_class': 'Heavy'}),
    );
    // Unlisted, PvP, WvW second tier, WvW first tier (boots, helm), raids.
    final armory = LegendaryArmory([
      armor(9, 'Helm'),
      armor(82334, 'Helm'),
      armor(82348, 'Helm'),
      armor(84176, 'Boots'),
      armor(82196, 'Helm'),
      armor(80384, 'Helm'),
    ]);

    expect(
      [for (final entry in armory.entries) (entry.id, entry.armorSource)],
      [
        (80384, ArmorSource.raids),
        (82196, ArmorSource.wvw),
        (84176, ArmorSource.wvw),
        (82348, ArmorSource.wvw),
        (82334, ArmorSource.pvp),
        (9, ArmorSource.other),
      ],
    );
  });

  testWidgets('shows missing items greyed out and recovers from errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    // Stands in for the Android navigation buttons.
    tester.view.padding = const FakeViewPadding(bottom: 100);
    addTearDown(tester.view.reset);
    final api = _api()..statusCodes['/account/legendaryarmory'] = 403;
    final cubit = LegendaryArmoryCubit(
      repository: LegendaryArmoryRepository(
        dio: api.dio,
        itemService: _Items(),
      ),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: [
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
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: const LegendaryArmoryView(),
          ),
        ),
      ),
    );
    await tester.runAsync(cubit.load);
    await tester.pump();
    expect(cubit.state, isA<ErrorLegendaryArmoryState>());

    api.statusCodes.clear();
    await tester.runAsync(cubit.load);
    await tester.pump();

    expect(find.text('2 sur 5 débloqués'), findsOneWidget);
    final tiles = tester.widgetList<LegendaryTile>(find.byType(LegendaryTile));
    expect(
      find.byType(ColorFiltered),
      findsNWidgets(tiles.where((tile) => !tile.entry.unlocked).length),
    );
    await tester.scrollUntilVisible(find.text('1/2'), 100);
    expect(find.text('1/2'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pump(const Duration(seconds: 1));
    expect(
      tester.getRect(find.byType(LegendaryTile).last).bottom,
      lessThanOrEqualTo(640 - 100),
    );
    expect(tester.takeException(), isNull);
  });
}
